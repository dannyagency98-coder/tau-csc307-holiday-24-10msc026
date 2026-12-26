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
- [In every app](#in-every-app)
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

- **Deadlines** for assignments, tests, exams and projects, with the days left and the next one on the ID page
- **Class timetable** with the next class on the ID page and a warning when two classes clash
- **Attendance tracker** that shows how many classes can still be missed while keeping 75%
- **Share card** as one picture with both sides
- **Emergency details** with a call button, also printed on the back of the card
- **Contact QR code** that saves the contact on any phone that scans it
- **Four card colours** that restyle the whole app

<table>
  <tr>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/front.png" width="240" alt="ID card"><br>ID card</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/qr_code.png" width="240" alt="Contact QR code"><br>Contact QR code</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/settings.png" width="240" alt="Settings and card colours"><br>Settings and card colours</td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/details.png" width="240" alt="Bio and contacts"><br>Bio and contacts</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/deadlines.png" width="240" alt="Deadlines"><br>Deadlines</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/dark.png" width="240" alt="Dark mode"><br>Dark mode</td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/timetable.png" width="240" alt="Class timetable"><br>Class timetable</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/attendance.png" width="240" alt="Attendance"><br>Attendance</td>
    <td align="center" width="33%"><img src="app1_profile_card/screenshots/share_card.png" width="240" alt="Share card"><br>Share card</td>
  </tr>
</table>

## App 2: Unit and CGPA Calculator

A two-tab tool for quick conversions and working out results.

Code: [`app2_unit_converter`](app2_unit_converter)

**Features**

- Live conversion for eight categories: temperature, length, weight, area, volume, speed, time and data
- Values can be typed or changed by dragging the ruler
- GPA on the 5.0 scale as courses are added, edited or removed
- Previous CGPA can be included
- Clear messages for empty, negative or non-numeric input

**Extras**

- **Semester history** that keeps every finished semester, draws the CGPA as a graph and can reopen the last one
- **Grade guide** with the score range, points and class of degree
- **Share my result** as a message
- **Conversion formula** under every result, with 2, 4 or 6 decimal places
- **Grade from score** when a mark out of 100 is typed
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
  <tr>
    <td align="center" width="33%"><img src="app2_unit_converter/screenshots/courses.png" width="240" alt="Courses and records"><br>Courses and records</td>
    <td align="center" width="33%"><img src="app2_unit_converter/screenshots/semesters.png" width="240" alt="Semester history"><br>Semester history</td>
    <td align="center" width="33%"><img src="app2_unit_converter/screenshots/grade_guide.png" width="240" alt="Grade guide"><br>Grade guide</td>
  </tr>
</table>

## App 3: Holiday Budget

An expense tracker for daily holiday spending.

Code: [`app3_expense_tracker`](app3_expense_tracker)

**Features**

- Total income, total expenses, balance and a 7-day spending chart
- Separate screen to add or edit a transaction, with category, account and date picker
- Filter by type, category or day
- Swipe left to delete, with Undo
- Monthly budget that starts again each month and warns when it is passed
- Amount shown in naira while it is typed

**Extras**

- **Bank, cash and mobile accounts**, each with its own balance and history, and a way to move money between them
- **Daily allowance** that shows how much can still be spent each day to stay in the budget
- **Six-month chart** of income and expenses; tap a month to open its report
- **Hide amounts** with the eye button when someone is looking
- **Use again** suggestions that fill in a past transaction with one tap
- **Money owed** page for money lent or borrowed, kept apart from the balance
- **Spreadsheet export** of every transaction as a CSV file
- **Search** by title or category while typing
- **Repeating transactions** that are added weekly or monthly on their own
- **Category limits** with a warning when an expense goes past one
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
  <tr>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/budgets.png" width="240" alt="Budgets and limits"><br>Budgets and limits</td>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/owed.png" width="240" alt="Money owed"><br>Money owed</td>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/search.png" width="240" alt="Search"><br>Search</td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/accounts.png" width="240" alt="Accounts"><br>Accounts</td>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/trend.png" width="240" alt="Last six months"><br>Last six months</td>
    <td align="center" width="33%"><img src="app3_expense_tracker/screenshots/hidden.png" width="240" alt="Hidden amounts"><br>Hidden amounts</td>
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

- **Text formatting** with headings, bold and bullet lists, plus undo and redo
- **Templates** for lectures, assignments, exams, shopping, packing and group meetings
- **Repeating tasks** that move to their next date when they are marked as done
- **Select several notes** to pin, label, archive or delete them together
- **Archive** for notes worth keeping but not worth seeing every day
- **Calendar** with a coloured dot for each note due, and new notes for the chosen day
- **Share**, **make a copy** and a **word count** for every note
- **Boxes or list** view, remembered for next time
- **Sorting** by last edited, newest, title or due date
- **Labels** such as School and Shopping, with a filter for each
- **Recently deleted** notes that can be restored for 30 days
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
  <tr>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/list.png" width="240" alt="List view"><br>List view</td>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/calendar.png" width="240" alt="Calendar"><br>Calendar</td>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/archive.png" width="240" alt="Archive"><br>Archive</td>
  </tr>
  <tr>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/format.png" width="240" alt="Text formatting"><br>Text formatting</td>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/templates.png" width="240" alt="Templates"><br>Templates</td>
    <td align="center" width="33%"><img src="app4_notes_app/screenshots/select.png" width="240" alt="Select several notes"><br>Select several notes</td>
  </tr>
</table>

## In every app

- Bottom tabs on phones that become a side bar on wide screens (the Unit and CGPA app keeps its two top tabs)
- **Settings** page with light, dark or phone appearance
- **Backup and restore** as text, and an option to erase everything
- About page with the open source licences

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
