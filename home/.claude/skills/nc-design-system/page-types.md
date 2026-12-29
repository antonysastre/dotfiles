# Page types

Every page in an app is one of these types. The type decides which questions a page has to answer; the app's `docs/DESIGN_SYSTEM.md` records the app's one answer to each question, under Patterns. All pages of a type then give the same answer.

This file prescribes no look. Where an app has not yet answered a question, the "usual answer" column gives the convention from the reference systems (`principles.md`) as a starting point, to be fitted to the app's existing design.

## Index (a list of records)

The job: find one record, or see what needs doing.

| Question | Usual answer |
|---|---|
| What is the title? | The plural noun |
| What is the primary action, and where? | Create, in the page header |
| How is one record shown? (row, card, table row, tile) | One way per app for the same kind of content |
| What opens the record? | The whole item |
| What may be done to a record without opening it? | As little as possible; one menu at most |
| Which facts does an item show, in what order and form? | Name first; the same facts in the same place on every item |
| How is the list ordered and grouped? | By what people look for first |
| How is it narrowed? (tabs, search, filters) and what is the default? | Few, visible, and the same mechanism on every index |
| Is there supporting content beside the list? | Only what helps choose what to open |
| What does it say when empty, and when a filter matches nothing? | Why, and the next step; different words for the two cases |
| How do long lists continue? | One mechanism per app |

## Record (one thing)

The job: understand one record and act on it.

| Question | Usual answer |
|---|---|
| How does one get back up? | The same way on every record page |
| What is the title, and how is state shown? | The record's name; state beside it |
| What is the primary action? | The thing people come to this record to do |
| Where do edit and delete live, and how does delete look and confirm? | One place and one style per app |
| What is the main content, and what is supporting? | What defines the record is main; facts and status are supporting |
| How are facts shown? (label and value) | One form per app |
| How are lists inside a record shown? | The same way as on their own index |

## Form (create or edit)

The job: get it saved without thinking.

| Question | Usual answer |
|---|---|
| Are create and edit the same form? | Yes |
| How wide, and how are fields laid out? | Narrow; one rhythm on every form |
| Where is the label, and how are optional fields marked? | Above; marked as optional |
| Is there help text, and when? | Only where most people would fail without it |
| How are long forms divided? | Titled groups, most important first |
| What are the actions called, in what order, and where? | Submit named for what happens, then cancel |
| Where does cancel go, and where does one land after saving? | Back to where the person came from; on the result |
| When and how are errors shown? | One way per app, with what was entered kept |
| Which control for which kind of choice? | The app's control table |

## Settings

The job: change how something behaves, rarely.

| Question | Usual answer |
|---|---|
| How are settings grouped and titled? | Stacked groups with short headings |
| Does a setting save at once or with a button? | One rule per kind of control |
| Do groups carry descriptions? | Only when the heading cannot say it |
| Where do dangerous settings go? | Last, apart |

## Home

The job: what should I do now.

| Question | Usual answer |
|---|---|
| What is shown first? | What needs the person's attention |
| How are items from other parts of the app shown? | Exactly as they are shown in their own index |
| What is the primary action? | The commonest thing to start |

## Flow (a step on the way somewhere)

| Question | Usual answer |
|---|---|
| How much per step? | One task |
| How does one go back, and what is the button called? | Always a way back; the button names the step |
| Where does it end? | On the result, saying what happens next |

## Sign-in (log in, password, invitation, sign-up)

| Question | Usual answer |
|---|---|
| What does the shell look like? | The same on every sign-in page |
| How are fields labelled and errors shown? | As in every other form |

## Guest page (people without an account)

| Question | Usual answer |
|---|---|
| What does the person see first? | What is being asked of them |
| How do answers save, and what confirms it? | Consistently; then what happens next |
| What does a closed or expired link show? | A page that explains, not an error |

## State pages (empty, not found, no permission, error)

| Question | Usual answer |
|---|---|
| What does it say? | What is the case, and the one useful thing to do |
| Does it look the same across the app? | Yes |
