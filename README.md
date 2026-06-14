## Features

- **Authentication**: Register, login, logout with Supabase session persistence
- **Notes CRUD**: Create, read, update, delete notes with real-time sync
- **Profile**: View/edit profile and upload profile pictures to Supabase Storage
- **Dark Mode**: Light/dark toggle on login and settings with persistent settings
- **Reminders**: Schedule local notifications for note reminders
- **Validation & Security**: Frontend validation, input sanitization, and Supabase RLS policies


## Setup

Supabase project:

- Project ref: `bhhplazgrbnwsuyprvhi`
- Project URL: `https://bhhplazgrbnwsuyprvhi.supabase.co`

### 1. Prerequisites

- Flutter SDK
- Supabase CLI
- The project's public anon key from Supabase dashboard

### 2. Link and migrate Supabase

```powershell
cd D:\.Commisions\NoteApps\smart_notes
supabase login
supabase init
supabase link --project-ref bhhplazgrbnwsuyprvhi
supabase db push
```

`supabase init` is only needed if the local Supabase folder does not already exist.

### 3. Run the app

```powershell
flutter pub get
flutter run 
```

## Testing

```bash
flutter test
```
