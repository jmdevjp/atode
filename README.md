# Todo App

A Flutter todo list app for iOS, Android, and Linux desktop.

## Features

- Add todos with a single tap
- Due date is automatically set randomly ~10 days out at 7:00, 13:00, or 20:00
- Todos sorted by due date (soonest first)
- Color-coded due dates: green (plenty of time), orange (<7 days), red (<3 days)
- Mark todos as done with a checkbox
- Delete todos by swiping left
- Pending / Done sections

## Getting Started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) 3.0+

### Run

```bash
flutter pub get
flutter run
```

### Platforms

| Platform | Command |
|----------|---------|
| Linux desktop | `flutter run -d linux` |
| Android | `flutter run -d android` |
| iOS | `flutter run -d ios` |
