# TAU-CSC 307 Holiday Practical Assignment

Four Flutter apps built for TAU-CSC 307: Mobile App Development with Flutter.

| | |
|---|---|
| **Full name** | Adhazor Daniel |
| **Matric number** | 24/10MSC026 |
| **Flutter version** | 3.50.4 (stable) |

## Apps

| Folder | App | What it covers |
|---|---|---|
| [`app1_profile_card`](app1_profile_card) | Student Digital ID | Layout, theming, reusable widgets |
| [`app2_unit_converter`](app2_unit_converter) | Unit and CGPA Calculator | State, forms, validation, tests |
| [`app3_expense_tracker`](app3_expense_tracker) | Holiday Budget | Navigation, filtering, swipe to delete |
| [`app4_notes_app`](app4_notes_app) | Offline Notes | CRUD, JSON, local storage, search |

## Running an app

Flutter 3.50.4 or newer is needed. Each folder is a separate project:

```bash
cd app1_profile_card
flutter pub get
flutter run
```

Run the tests from the same folder with `flutter test`.

## App 1: Student Digital ID

- Hanging ID card with avatar, name, department, level and matric number; tap or drag it to turn it over
- Barcode on the back drawn with `CustomPainter` in Code 39 format
- Bio and a contact list where tapping a row copies the value
- Light and dark mode switch
- Edit screen for every detail, including the photo, saved on the device
- Two-column layout on tablets and wide screens

| ID card | Back of the card | Dark mode |
|---|---|---|
| <img src="app1_profile_card/screenshots/front.png" width="220" alt="Front of the student ID card"> | <img src="app1_profile_card/screenshots/back.png" width="220" alt="Back of the card with a barcode"> | <img src="app1_profile_card/screenshots/dark.png" width="220" alt="Profile in dark mode"> |

| Bio and contacts | Edit profile |
|---|---|
| <img src="app1_profile_card/screenshots/details.png" width="220" alt="Bio and contact list"> | <img src="app1_profile_card/screenshots/edit.png" width="220" alt="Edit profile form"> |

## App 2: Unit and CGPA Calculator

- Live conversion for temperature, length and weight, by typing or dragging the ruler
- Swap button and a list of every other unit in the category
- GPA on the 5.0 scale, shown on a gauge with the class of degree boundaries
- Add, edit and remove courses, with Undo; courses are saved on the device
- Optional previous CGPA and units to work out the new CGPA
- Validation for empty fields, text, negative units and temperatures below absolute zero
- Unit tests and widget tests

| Converter | Validation | CGPA | Add a course |
|---|---|---|---|
| <img src="app2_unit_converter/screenshots/converter.png" width="220" alt="Temperature conversion with a ruler"> | <img src="app2_unit_converter/screenshots/validation.png" width="220" alt="Error for a negative length"> | <img src="app2_unit_converter/screenshots/cgpa.png" width="220" alt="GPA gauge with a list of courses"> | <img src="app2_unit_converter/screenshots/add_course.png" width="220" alt="Form for adding a course"> |

## App 3: Holiday Budget

- Remaining balance, total income and total expenses
- Spending chart for the last 7 days; tap a bar to see that day
- Spending budget with progress
- Separate screen for adding or editing a transaction, with category and date picker
- Filters by type and category
- Swipe left to delete, with Undo
- Transactions are saved on the device

| Home | Transactions | Undo delete |
|---|---|---|
| <img src="app3_expense_tracker/screenshots/home.png" width="220" alt="Balance, spending chart and budget"> | <img src="app3_expense_tracker/screenshots/ledger.png" width="220" alt="Transactions grouped by day"> | <img src="app3_expense_tracker/screenshots/undo.png" width="220" alt="Undo message after deleting"> |

| One day selected | Add transaction | Date picker | Dark mode |
|---|---|---|---|
| <img src="app3_expense_tracker/screenshots/filter.png" width="220" alt="Spending for one day"> | <img src="app3_expense_tracker/screenshots/add.png" width="220" alt="Add transaction form"> | <img src="app3_expense_tracker/screenshots/date_picker.png" width="220" alt="Date picker"> | <img src="app3_expense_tracker/screenshots/home_dark.png" width="220" alt="Home in dark mode"> |

## App 4: Offline Notes

- Create, read, edit and delete notes, with Undo after deleting
- Six paper colours, shown on a wall of notes
- Mark notes as done or pin them to the top
- Real-time search through titles and content, with filters
- Saved as a JSON list with `shared_preferences`, so notes survive a restart
- Warning before unsaved changes are discarded

| Home | Search | Editor |
|---|---|---|
| <img src="app4_notes_app/screenshots/home.png" width="220" alt="Wall of coloured notes"> | <img src="app4_notes_app/screenshots/search.png" width="220" alt="Search results"> | <img src="app4_notes_app/screenshots/editor.png" width="220" alt="Note editor"> |

| After restart | Dark mode |
|---|---|
| <img src="app4_notes_app/screenshots/after_restart.png" width="220" alt="Saved note after reopening the app"> | <img src="app4_notes_app/screenshots/home_dark.png" width="220" alt="Home in dark mode"> |

## Project structure

Each app keeps its code in `lib/` using the folders it needs:

```
lib/
├── main.dart     entry point
├── app.dart      MaterialApp and theme setup
├── models/       data classes
├── services/     storage and calculations
├── state/        ChangeNotifier stores
├── screens/      full pages
├── widgets/      reusable parts of the UI
├── utils/        formatting and validation helpers
└── theme/        colours and component styles
```

## Credits

The typeface is [Bricolage Grotesque](https://github.com/ateliertriay/bricolage), used under the SIL Open Font License included in each app.

The screenshots show the web build of each app at iPhone 16 size, placed inside a phone frame.
