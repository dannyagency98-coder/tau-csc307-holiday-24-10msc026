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

- ID card with avatar, name, department, level and matric number
- Barcode drawn with `CustomPainter` in Code 39 format, so a scanner can read the matric number
- Contact list where tapping a row copies the value
- Light and dark mode switch
- Two-column layout on tablets and wide screens

| Light mode | Contact and theme switch | Dark mode |
|---|---|---|
| <img src="app1_profile_card/screenshots/light.png" width="240" alt="Student ID card in light mode"> | <img src="app1_profile_card/screenshots/contact.png" width="240" alt="Contact list and dark mode switch"> | <img src="app1_profile_card/screenshots/dark.png" width="240" alt="Profile in dark mode"> |

## App 2: Unit and CGPA Calculator

- Live conversion for temperature, length and weight, with a swap button and a list of every unit
- GPA on the 5.0 scale, updated as courses are added or removed
- Optional previous CGPA and units to work out the new CGPA
- Validation for empty fields, text, negative units and temperatures below absolute zero
- Unit tests and widget tests

| Converter | Validation | CGPA |
|---|---|---|
| <img src="app2_unit_converter/screenshots/converter.png" width="240" alt="Length conversion"> | <img src="app2_unit_converter/screenshots/validation.png" width="240" alt="Error for a negative length"> | <img src="app2_unit_converter/screenshots/cgpa.png" width="240" alt="GPA with a list of courses"> |

## App 3: Holiday Budget

- Balance, total income, total expenses and a spending budget with progress
- Separate screen for adding a transaction, with category and date picker
- Filters by type and category
- Swipe left to delete, with Undo
- Transactions are saved on the device

| Home | Filter | Undo delete |
|---|---|---|
| <img src="app3_expense_tracker/screenshots/home.png" width="240" alt="Balance and transactions"> | <img src="app3_expense_tracker/screenshots/filter.png" width="240" alt="Expenses only"> | <img src="app3_expense_tracker/screenshots/undo.png" width="240" alt="Undo message after deleting"> |

| Add transaction | Date picker | Dark mode |
|---|---|---|
| <img src="app3_expense_tracker/screenshots/add.png" width="240" alt="Add transaction form"> | <img src="app3_expense_tracker/screenshots/date_picker.png" width="240" alt="Date picker"> | <img src="app3_expense_tracker/screenshots/home_dark.png" width="240" alt="Home in dark mode"> |

## App 4: Offline Notes

- Create, read, edit and delete notes, with Undo after deleting
- Mark notes as done or pin them to the top
- Real-time search through titles and content, with filters
- Saved as a JSON list with `shared_preferences`, so notes survive a restart
- Warning before unsaved changes are discarded

| Home | Search | Editor | After restart |
|---|---|---|---|
| <img src="app4_notes_app/screenshots/home.png" width="200" alt="List of notes"> | <img src="app4_notes_app/screenshots/search.png" width="200" alt="Search results"> | <img src="app4_notes_app/screenshots/editor.png" width="200" alt="Note editor"> | <img src="app4_notes_app/screenshots/after_restart.png" width="200" alt="Saved note after reopening the app"> |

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

The screenshots were taken from the web build of each app at phone size.
