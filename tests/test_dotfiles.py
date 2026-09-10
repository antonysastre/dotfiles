import os
from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class DotfilesTests(unittest.TestCase):
    def test_stow_conflicts_preserve_files_and_backups(self):
        setup = (ROOT / "setup").read_text()
        function = "stow_home() {" + setup.split("stow_home() {", 1)[1].split("\n}", 1)[0] + "\n}"
        function = function.replace('$HOME', '$REVIEW_TARGET')
        with tempfile.TemporaryDirectory() as directory:
            base = Path(directory)
            package = base / "packages" / "home"
            target = base / "target"
            for folder in (package / ".claude", target / ".claude"):
                folder.mkdir(parents=True)
            (package / ".zshrc").write_text("tracked shell")
            (package / ".claude/settings.json").write_text("{}")
            originals = {
                ".zshrc": "local shell",
                ".zshrc.stow-backup": "older backup",
                ".claude/settings.json": "local settings",
            }
            for name, content in originals.items():
                (target / name).write_text(content)
            env = dict(os.environ, DOTFILES=str(package.parent), REVIEW_TARGET=str(target))
            result = subprocess.run(["bash", "-c", function + "\nstow_home"], env=env, capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("settings.json", result.stderr)
            for name, content in originals.items():
                self.assertEqual((target / name).read_text(), content)
            (target / ".zshrc").unlink()
            (target / ".claude/settings.json").unlink()
            for _ in range(2):
                result = subprocess.run(["bash", "-c", function + "\nstow_home"], env=env, capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stderr)
            self.assertTrue((target / ".zshrc").is_symlink())
            self.assertEqual((target / ".zshrc.stow-backup").read_text(), "older backup")

    def test_killport_in_both_shells(self):
        script = '''
source "$1"
lsof() {
    printf '%s\n' "$*" >&2
    printf '111\n222\n'
}
kill() { printf '<%s>\n' "$@"; }
killport 03070
'''
        for shell in ("bash", "zsh"):
            with self.subTest(shell=shell):
                result = subprocess.run([shell, "-f", "-c", script, "review", str(ROOT / "home/.aliases")], capture_output=True, text=True)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(result.stdout, "<111>\n<222>\n")
                self.assertIn("-iTCP:3070 -sTCP:LISTEN", result.stderr)
                for argument in ("", "0", "65536", "-1", "abc", "80 81"):
                    invalid = 'source "$1"; lsof() { echo unexpected; }; killport ' + argument
                    result = subprocess.run([shell, "-f", "-c", invalid, "review", str(ROOT / "home/.aliases")], capture_output=True, text=True)
                    self.assertEqual(result.returncode, 2, (shell, argument, result.stderr))
                    self.assertEqual(result.stdout, "")



if __name__ == "__main__":
    unittest.main()
