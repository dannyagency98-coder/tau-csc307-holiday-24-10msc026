# TAU-CSC 307 Holiday Practical Assignment

| | |
|---|---|
| **Name** | Adhazor Daniel |
| **Matric number** | 24/10MSC026 |
| **Department** | Computer Science, 300 Level |
| **Flutter version** | 3.50.4 (stable) |

## Contents

- [App 1: Student Digital ID](#app-1-student-digital-id)
- [App 2: Unit and CGPA Calculator](#app-2-unit-and-cgpa-calculator)
- [App 3: Holiday Budget](#app-3-holiday-budget)
- [App 4: Offline Notes](#app-4-offline-notes)
- [Run an app](#run-an-app)
- [Project structure](#project-structure)

## App 1: Student Digital ID

A student ID card that hangs from a lanyard and turns over when tapped or dragged.

Code: [`app1_profile_card`](app1_profile_card)

**Features**

- Avatar, name, matric number, department, level and bio
- Contact list; tap a row to email, call or open GitHub, or copy it with the button beside it
- Light and dark mode switch
- Edit screen for every detail, including the photo, with a warning before unsaved changes are lost
- Barcode of the matric number on the back of the card

**Extras**

- **Contact QR code** that saves the contact on any phone that scans it
- **Four card colours** that restyle the whole app

<table>
  <tr>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/front.png" width="240" alt="ID card"><br>ID card</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/qr_code.png" width="240" alt="Contact QR code"><br>Contact QR code</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/card_colours.png" width="240" alt="Card colours"><br>Card colours</td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/details.png" width="240" alt="Bio and contacts"><br>Bio and contacts</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/edit.png" width="240" alt="Edit profile"><br>Edit profile</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/dark.png" width="240" alt="Dark mode"><br>Dark mode</td>
  </tr>
</table>

## App 2: Unit and CGPA Calculator

A two-tab tool for quick conversions and working out results.

Code: [`app2_unit_converter`](app2_unit_converter)

**Features**

- Live temperature, length and weight conversion, by typing or dragging the ruler
- GPA on the 5.0 scale as courses are added, edited or removed
- Previous CGPA can be included, and **Finish semester** adds the current courses to it
- Clear messages for empty, negative or non-numeric input

**Extras**

- **Target planner** that shows the GPA needed to reach a chosen CGPA
- **Saved conversions** that reopen with one tap, with Undo when one is removed

<table>
  <tr>
    <td align="center" width="33%"><img src="app2_unit_converter/screenshots/converter.png" width="240" alt="Converter"><br>Converter</td>
    <td align="center" width="33%"><img src="app2_unit_converter/screenshots/saved.png" width="240" alt="Saved conversions"><br>Saved conversions</td>
    <td align="center" width="33%"><img src="app2_unit_converter/screenshots/validation.png" width="240" alt="Validation"><br>Validation</td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="app2_unit_converter/screenshots/cgpa.png" width="240" alt="CGPA and target"><br>CGPA and target</td>
    <td align="center" width="33%"><img src="app2_unit_converter/screenshots/target.png" width="240" alt="Set a target"><br>Set a target</td>
    <td align="center" width="33%"><img src="app2_unit_converter/screenshots/add_course.png" width="240" alt="Add a course"><br>Add a course</td>
  </tr>
</table>

## App 3: Holiday Budget

An expense tracker for daily holiday spending.

Code: [`app3_expense_tracker`](app3_expense_tracker)

**Features**

- Total income, total expenses, balance and a 7-day spending chart
- Separate screen to add or edit a transaction, with category and date picker
- Filter by type, category or day
- Swipe left to delete, with Undo
- Monthly budget that starts again each month and warns when it is passed
- Amount shown in naira while it is typed

**Extras**

- **Monthly report** with a category breakdown and a comparison with the month before
- **Savings goal** with money added or taken out

<table>
  <tr>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/home.png" width="240" alt="Home"><br>Home</td>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/filter.png" width="240" alt="Filter by category"><br>Filter by category</td>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/undo.png" width="240" alt="Swipe to delete and Undo"><br>Swipe to delete and Undo</td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/add.png" width="240" alt="Add a transaction"><br>Add a transaction</td>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/report.png" width="240" alt="Monthly report"><br>Monthly report</td>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/savings.png" width="240" alt="Savings goal"><br>Savings goal</td>
  </tr>
</table>

## App 4: Offline Notes

Notes and tasks that stay on the phone after the app is closed.

Code: [`app4_notes_app`](app4_notes_app)

**Features**

- Create, read, edit and delete notes, with Undo
- Mark as done, pin to the top and choose a paper colour
- Filter by all, to do, due or done
- Search titles, text and checklist items while typing
- Saved as JSON with `shared_preferences`

**Extras**

- **Checklists** that can be ticked from the note card
- **Due dates** with badges, sorted by date in the Due filter

<table>
  <tr>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/home.png" width="240" alt="Home"><br>Home</td>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/checklist.png" width="240" alt="Note with a checklist"><br>Note with a checklist</td>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/due.png" width="240" alt="Due notes"><br>Due notes</td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/search.png" width="240" alt="Search"><br>Search</td>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/after_restart.png" width="240" alt="Saved after a restart"><br>Saved after a restart</td>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/home_dark.png" width="240" alt="Dark mode"><br>Dark mode</td>
  </tr>
</table>

## Run an app

Each folder is a separate Flutter project. With Flutter 3.50.4 or newer:

```bash
cd app1_profile_card
flutter pub get
flutter run
```

Every app has unit and widget tests, which run with `flutter test`.

## Project structure

```
lib/
├── main.dart     entry point
├── app.dart      app setup and theme
├── models/       data classes
├── services/     storage and calculations
├── state/        ChangeNotifier stores
├── screens/      full pages
├── widgets/      reusable parts of the UI
├── utils/        formatting and validation helpers
└── theme/        colours and component styles
```

Each app uses the folders it needs.

## Credits

The typeface is [Bricolage Grotesque](https://github.com/ateliertriay/bricolage), used under the SIL Open Font License. The screenshots show the web build of each app at iPhone 16 size, placed inside a phone frame.
