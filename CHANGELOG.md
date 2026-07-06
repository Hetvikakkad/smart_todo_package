## 1.2.2

- Optional authentication token support (`authToken`, `authTokenProvider`)
- `requireAuth` for projects where a token is compulsory
- Runtime token update via `TodoPackage.updateAuthToken`
- Custom auth header name and scheme (default Bearer)

## 1.2.1

- Fix priority filter when switching Self/Assigned tabs
- Case-insensitive priority matching
- Scrollable New Task sheet (no bottom overflow)
- Assign-to dropdown shows name only (no overflow)
- Validation alerts shown inside the form

## 1.2.0

- Premium dark UI redesign with coral accents and glow effects
- Progress ring, glass-style task cards, and icon priority filters
- Dark-themed add-task sheet and empty/loading states

## 1.1.5

- Show validation alerts inside the New Task form (not behind the sheet)

## 1.1.2

- Load assign-to user list from API when creating assigned tasks
- Improved assignee dropdown with loading, retry, and user email display

## 1.1.1

- Fix pub.dev homepage and repository links to point to the correct GitHub repo

## 1.1.0

- Self Task vs Assigned Task types with tab filtering
- Assign tasks to other people from the add-task sheet
- Task detail screen with in-task chat between participants
- `TodoUser` config for current user context
- `GET /users` assignees API support

## 1.0.0

- Initial release with Clean Architecture, BLoC, offline sync, and customization support.
