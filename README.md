# Legends Sports Club — Phase 1.2 Interactive Flutter Web Demo

An interactive frontend prototype for **Legends Sports Club** featuring a clean public landing page, role-aware demo login, role-filtered navigation, a personal Player Portal, and full club/tournament management for Organizers and Administrators.

> **DEMO MODE**: This Phase 1.2 application runs locally on Flutter Web with deterministic seeded sample data and simulated local sessions persisted in browser storage (`shared_preferences`). It is **not** connected to Supabase, Firebase Auth, payment gateways, or any external APIs. Route guards are demo simulations only.

---

## Tech Stack

- **Framework**: Flutter Web (Dart)
- **State Management**: Riverpod (`flutter_riverpod`)
- **Routing & Guards**: GoRouter (`go_router`) with reactive Riverpod role redirects
- **Architecture**: Feature-first modules with Repository Pattern
- **Typography & Formatting**: `google_fonts` (Plus Jakarta Sans), `intl` (Indian Rupee `₹` & date formatting)
- **Local Demo Persistence**: `shared_preferences` (browser `localStorage`)

---

## Role Pathways & Navigation

### 1. Public Visitor (`/`)
- Opens a clean landing page (no desktop sidebar) displaying only three primary actions:
  - **View Tournaments** (`/tournaments`)
  - **Player Login** (`/login?tab=player`)
  - **Admin Login** (`/login?tab=admin`)
- Includes a subtle link to **Register without logging in** (`/register`) and a secondary Club Announcements box below.

### 2. Role-Aware Demo Login (`/login`)
- Single `/login` screen with **Player Login** and **Admin / Organizer** tabs and a **Back to Home** link.
- Roles are determined automatically by the selected demo account (users cannot assign themselves admin permissions).
- Passcode for optional credential entry on all seeded accounts: `demo123`.

| Role | Name | Username | Email | Linked Member |
| --- | --- | --- | --- | --- |
| **ADMIN** | Hit Bhai | `admin.hit` | `hit@legendsdemo.in` | — |
| **ORGANIZER** | Divyesh | `org.divyesh` | `divyesh@legendsdemo.in` | — |
| **ORGANIZER** | Rahul Kadam | `org.rahul` | `rahul.kadam@legendsdemo.in` | — |
| **PLAYER** | Rohan Patel | `player1` | `rohan.patel1@example.in` | `LSC-001` (`mem_1`) |
| **PLAYER** | Aman Sinha | `player2` | `aman.sinha2@example.in` | `LSC-002` (`mem_2`) |
| **PLAYER** | Deepak Yadav | `player3` | `deepak.yadav3@example.in` | `LSC-003` (`mem_3`) |
| **PLAYER** | Himanshu Rai | `player4` | `himanshu.rai4@example.in` | `LSC-004` (`mem_4`) |
| **PLAYER** | Ravi Chauhan | `player5` | `ravi.chauhan5@example.in` | `LSC-005` (`mem_5`) |

### 3. Player Pathway (`/player/home`)
- Desktop sidebar & mobile bottom navigation with **3 items**:
  1. **Home** (`/player/home`): Shows 3 things — **Enrolled Tournaments**, **Next Match**, and **My Profile** summary.
  2. **My Tournaments** (`/player/tournaments`): Player's registrations grouped by Upcoming, Active, Completed, and Cancelled, with fixture details (`/player/tournaments/:id`).
  3. **Profile** (`/player/profile`): Linked member profile details, participation history, and profile editor (name, email, mobile, playing preference, avatar style).

### 4. Admin & Organizer Pathway (`/admin/home`)
- Clean Dashboard featuring **4 main actions** (**Manage Tournaments**, **Registrations**, **Matches**, **Club Members**) plus a **Secondary Tools** group.
- Desktop sidebar & mobile drawer:
  - **Primary**: Dashboard (`/admin/home`), Manage Tournaments (`/tournaments`), Registrations (`/registrations`), Matches (`/matches`), Club Members (`/members`)
  - **More Tools (Secondary)**: Auction & Teams (`/auction`, `/teams`), Announcements (`/announcements`), and Settings (`/admin/settings`, `/admin/users` — **ADMIN only**, hidden from Organizers).

### 5. Route Protection & Sessions
- Unauthenticated users visiting protected URLs are redirected to `/login`.
- Authenticated users visiting unauthorized URLs are redirected to their own role home page (`/player/home` or `/admin/home`).
- Sessions persist across browser refreshes via `shared_preferences`.
- **Logout** clears the session and returns to `/`.
- **Reset Demo Data** restores all seeded records and clears the active session.

---

## Supported Sports & Seeded Data

- **6 Sports**: Ground Cricket, Box Cricket, Badminton, Table Tennis, Volleyball, Pickleball
- **120 Members**, **4 Tournaments**, **52 Registrations**, **4 Cricket Auction Teams** (₹1,00,000 purse each), **25 Auction Players**, **10 Matches**, **5 Announcements**, and **8 Demo Accounts**.

---

## Running Locally & Verification

```bash
flutter pub get
flutter run -d chrome

flutter analyze
flutter test
flutter build web
```

## Hosting on GitHub Pages

This repository includes a GitHub Actions workflow at `.github/workflows/deploy-pages.yml` that runs `flutter analyze`, `flutter test`, builds Flutter Web with the repository base href, and deploys to GitHub Pages on every push to `main`.

1. Create a GitHub repository (for example, `legends_sports_club`).
2. Add the remote and push `main`:
   ```bash
   git remote add origin https://github.com/<your-username>/<your-repo>.git
   git push -u origin main
   ```
3. In your GitHub repository, open **Settings → Pages → Source** and choose **GitHub Actions**.
4. Once the workflow finishes, your live demo will be available at `https://<your-username>.github.io/<your-repo>/`.
