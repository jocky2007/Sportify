# Sportify: Sports Streaming App (Flutter)

A Mobile Computing university project. Sportify is a dark-themed sports highlights app built with Flutter. It has a splash screen, hardcoded demo login, a home feed, sports categories, live search, a profile page and an embedded YouTube player with related videos.

**Demo login:** `admin@sportify.com` / `sport123` (or create your own account with **Sign Up**)

---

## Step 1: Architecture and packages

### How the app is organised

```
lib/
  main.dart                     App entry: MaterialApp, ThemeData, named routes
  constants/
    app_colors.dart             All colours (dark navy + electric green/blue)
    app_constants.dart          Text, route names, DEMO credentials
  models/
    video_model.dart            VideoModel: videoId, title, category, thumbnail, description, duration
    sport_category.dart         SportCategory: name, icon, colour
  data/
    dummy_videos.dart           7 real YouTube highlights + filter/search/related helpers
    sport_categories.dart       The 6 sports (Football, Basketball, Cricket, Tennis, Formula 1, UFC)
  services/
    auth_service.dart           Hardcoded login check + logout (clears navigation stack)
    youtube_service.dart        Creates the YouTube controller, thumbnail + ID helpers
  screens/
    splash_screen.dart          Animated logo, then auto-navigates to Login after 3 s
    login_screen.dart           Form + validation + password toggle + SnackBar errors
    main_screen.dart            Bottom navigation shell (Home / Sports / Search / Profile)
    home_screen.dart            App bar, featured banner, categories, trending grid
    signup_screen.dart          Sign Up form (local accounts)
    live_screen.dart            Live tab: Matches + Players from TheSportsDB
    player_detail_screen.dart   One player's full profile
    sports_screen.dart          Choose a sport, see its videos (ListView.builder)
    search_screen.dart          Live title search with "No results found"
    video_player_screen.dart    YouTube player, play/pause, full screen, details, related videos
    profile_screen.dart         User info, About Sportify, Logout
  widgets/
    sportify_logo.dart          Custom logo + "SPORTIFY" wordmark (drawn with widgets, no image files)
    network_thumbnail.dart      Image.network with loading spinner + error fallback
    video_card.dart             Reusable video card (large + compact layouts)
    sport_category_card.dart    Reusable, animated sport card
    featured_banner.dart        Large promotional banner with "Watch Now"
test/
  widget_test.dart              Tests for splash → login, validation and credentials
android/app/src/main/
  AndroidManifest.xml           Adds the INTERNET permission
```

### Navigation flow

```
SplashScreen ──(3 s, pushReplacementNamed)──► LoginScreen ──(valid login, pushReplacementNamed)──► MainScreen
                                                    ▲                                                │
                                                    └──── Logout (pushNamedAndRemoveUntil) ◄─────────┤
                                                                                                     │
          MainScreen (BottomNavigationBar + IndexedStack): Home | Sports | Search | Profile          │
                     any video card ──(Navigator.push)──► VideoPlayerScreen ──(Navigator.pop)──► back
```

- **Named routes** (`/`, `/login`, `/main`) are used for the main app flow.
- **Navigator.push with MaterialPageRoute** is used to open the video player, because the screen needs a `VideoModel` passed through its constructor.

### Packages

| Package | Why |
|---|---|
| `youtube_player_iframe` (^5.2.1) | Embeds YouTube's official IFrame player. Gives us play/pause, full screen (`YoutubePlayerScaffold`) and `loadVideoById` for related videos. Actively maintained, and it uses `webview_flutter` internally. |
| `cupertino_icons` | Default icon font from `flutter create`. |
| `flutter_lints` (dev) | Recommended code-style rules. |

There is no Firebase, backend, database or state-management library. All state uses `setState()`.

**Requirements:** Flutter **3.27 or newer** (the code uses `Color.withValues`, which replaced the deprecated `withOpacity`). Check with `flutter --version`.

---

## Step 2: pubspec.yaml

See `pubspec.yaml` in this folder. It contains the complete file.

## Step 3: Dart files

Every Dart file is in `lib/` (see the tree above). Each file is complete, with comments explaining the Flutter concepts it uses.

---

## Step 4: Android configuration

1. **Internet permission (required).** Use the provided `android/app/src/main/AndroidManifest.xml`. The key line is:
   ```xml
   <uses-permission android:name="android.permission.INTERNET" />
   ```
   It also sets the launcher label to **Sportify** and turns on hardware acceleration, which helps the video WebView.

2. **Minimum SDK.** `youtube_player_iframe` uses a WebView, which needs Android 5.0 (API 21) or newer. New Flutter projects already use `flutter.minSdkVersion` (21 or higher), so usually **no change is needed**. If the build fails with a `minSdkVersion` error, open `android/app/build.gradle.kts` (or `build.gradle` on older projects) and set:
   ```kotlin
   defaultConfig {
       minSdk = 21          // Groovy build.gradle: minSdkVersion 21
       ...
   }
   ```

3. **Emulator.** Use an emulator image **with Google Play / Google APIs** so it has an up-to-date Android System WebView.

---

## Step 5: Open in Android Studio

1. Unzip the project. Install Flutter 3.27+ and the **Flutter** and **Dart** plugins in Android Studio.
2. Open a terminal **inside the unzipped `sportify` folder** and run this **once**. It adds the Android build files (Gradle, launcher icons, MainActivity) that match YOUR Flutter version, and does not overwrite the files already here:
   ```bash
   flutter create --org com.university --platforms android --project-name sportify .
   flutter pub get
   ```
3. In Android Studio choose **File > Open** and select the `sportify` folder.
4. Start an emulator (Device Manager, with Google Play image) or plug in a phone, then press the green **Run** button (or `flutter run`).

---

## Step 6: Install and run

```bash
flutter devices          # check that an emulator or phone is connected
flutter run              # build and launch on the connected device
```

Useful extras:
```bash
flutter analyze          # check for code problems
flutter test             # run the widget tests
flutter build apk --release   # build an installable APK (build/app/outputs/flutter-apk/)
```

To use a physical phone, turn on **Developer options → USB debugging**, connect it by USB and accept the prompt on the phone.

---

## Step 7: How to test each feature

| Feature | What to do | Expected result |
|---|---|---|
| **Splash screen** | Launch the app | Logo fades and scales in, with "SPORTIFY" and "YOUR SPORTS. YOUR PASSION.". After about 3 s the Login screen opens. Pressing Back does not return to the splash. |
| **Valid login** | Enter `admin@sportify.com` / `sport123`, or tap the demo box to fill them, then tap **LOG IN** | Spinner for about 0.8 s, a "Welcome back, Admin!" SnackBar, then the Home screen opens. |
| **Empty fields** | Tap LOG IN with empty fields | Red messages appear: "Please enter your email" and "Please enter your password". |
| **Bad email format** | Type `admin@sportify` | "Please enter a valid email address". |
| **Wrong password** | Correct email, password `wrong123` | Red SnackBar: "Invalid email or password". |
| **Password toggle** | Tap the eye icon | Password switches between hidden and visible. It is hidden by default. |
| **Home screen** | Scroll the page | Featured banner, Sports Categories row and Trending Highlights grid. |
| **Watch Now** | Tap **Watch Now** on the banner | The featured Wimbledon final video opens in the player. |
| **Home categories** | Tap "Formula 1" in the category row | The grid filters to F1 videos and the header changes to "Formula 1 Highlights". Tap "All" to reset. |
| **Bottom navigation** | Tap Home / Sports / Search / Profile | Each tab opens. Text typed in Search is kept when you switch tabs (IndexedStack). |
| **Sports screen** | Sports tab, then tap each sport | The list below shows only that sport's highlights, with a count. |
| **Search** | Type `final`, then `grand prix`, then `xyz` | Results update on every keystroke. `xyz` shows "No results found". The X button clears the search. |
| **YouTube playback** | Tap any video card | Player screen opens and the video autoplays. Title, sport, duration, channel and description appear below it. |
| **Play / Pause** | Tap the **Pause / Play** button, or tap the video itself | Video pauses and resumes. The button label follows the player state. |
| **Full screen** | Tap the full-screen icon in the player's bottom-right corner | The video fills the screen in landscape. Tap it again or press Back to exit. |
| **Related videos** | Scroll down and tap a related video | The new video loads in the same player and the page scrolls to the top. |
| **Back** | Tap the back arrow | Returns to the previous screen. The player is disposed. |
| **Logout** | App bar logout icon, or **LOG OUT** on Profile, then confirm | Login screen opens. Pressing the Android Back button now closes the app because the stack was cleared. |
| **Responsive layout** | Rotate the device or use a tablet emulator | The Home grid changes to 2 or 3 columns. On wide screens the player shows related videos beside it. |

### If a video won't play

YouTube owners can block embedding, restrict regions or delete videos at any time. In that case the app shows a red message under the player instead of crashing. To replace a video:

1. Find a highlight on YouTube and copy its link, e.g. `https://www.youtube.com/watch?v=ABCdef12345`.
2. The **video ID** is the 11 characters after `v=`: `ABCdef12345`. For `youtu.be/ABCdef12345` links, it is the part after the slash. `YoutubeService.extractVideoId()` can do this for you.
3. In `lib/data/dummy_videos.dart`, change `videoId` and the ID inside `thumbnailUrl` (`https://img.youtube.com/vi/ABCdef12345/hqdefault.jpg`). Update the title, description and duration too.
4. Hot restart (press `R` in the terminal running `flutter run`).

**Check embedding first:** on YouTube, click **Share → Embed**. If there is no Embed option, the owner has disabled it. Official league and club channels usually allow embedding. Re-upload channels are often taken down.

**"Error 152/153" or "video player configuration error":** run `flutter pub upgrade youtube_player_iframe` to get the latest package version. Then try on a device or emulator with an updated Android System WebView (update it from the Play Store).

### Video sources used

| Sport | Video | Channel |
|---|---|---|
| Tennis | Djokovic v Alcaraz, 2024 Wimbledon Final highlights | Wide World of Sports |
| Football | Southampton 1-2 Arsenal, extended highlights | Southampton FC |
| Basketball | Pacers vs Thunder, 2025 NBA Finals Game 7 | House of Highlights |
| Cricket | India vs New Zealand, T20 World Cup 2026 Final | Willow by Cricbuzz |
| Formula 1 | 2025 United States GP race highlights | FORMULA 1 |
| Formula 1 | 2025 Italian GP full race highlights | ESPN F1 |
| UFC | Du Plessis vs Usman fight highlights | UFC (page couldn't be checked; replace if it won't play) |

Durations marked `~` are approximate. Check them on YouTube and edit `dummy_videos.dart` if needed. They are display-only.

---

## Step 8: Flutter fundamentals by screen (viva notes)

### main.dart
- **MaterialApp**: root of the app. Holds the theme, `initialRoute` and the `routes` map (named routes).
- **ThemeData**: one place for colours, button shapes, input field style, SnackBar style, bottom bar colours and page transitions (`ZoomPageTransitionsBuilder`). Widgets pick up the style automatically.
- **StatelessWidget**: `SportifyApp` has no changing data.

### Splash screen (`splash_screen.dart`)
- **StatefulWidget** with **initState()**: creates the `AnimationController`, the fade/scale animations and a `Timer`.
- **dispose()**: cancels the timer and disposes the controller to prevent memory leaks.
- **FadeTransition + ScaleTransition** with `CurvedAnimation` for animation.
- **Navigator.pushReplacementNamed**: replaces the splash, so Back can't return to it.
- **MediaQuery**: logo size depends on screen width. **Column**, **Expanded**, **SizedBox**, **Container** with a gradient.

### Login screen (`login_screen.dart`)
- **Form + GlobalKey<FormState>**: `_formKey.currentState!.validate()` runs every field's `validator`.
- **TextFormField** with validators for empty fields, email format (RegExp) and minimum length.
- **TextEditingController**: reads the typed text. Disposed in `dispose()`.
- **setState()**: toggles `_isPasswordHidden` (via `obscureText`) and `_isLoading`.
- **IconButton** (eye icon), **ElevatedButton** (login), **InkWell** (tap-to-fill demo box).
- **SnackBar** via `ScaffoldMessenger` for success and error feedback.
- `mounted` check after `await`. Credentials come from `AppConstants`, not the UI.

### Main screen (`main_screen.dart`)
- **BottomNavigationBar** + `_currentIndex` changed with **setState()**.
- **IndexedStack** keeps all four tabs alive so their state is kept.
- Passes a **callback** (`onProfileTap`) to Home: child-to-parent communication.

### Home screen (`home_screen.dart`)
- **AppBar** with `actions` (**IconButton**s for profile and logout).
- **ListView** (whole page), horizontal **ListView.builder** (categories), **GridView.builder** (trending).
- **LayoutBuilder**: chooses 1, 2 or 3 grid columns from the available width (responsive).
- **setState()** on category tap filters the videos.
- **Navigator.push** with **MaterialPageRoute** passes a `VideoModel` to the player.
- **Stack** inside `FeaturedBanner` and `VideoCard` (image, gradient, text, badges, `Positioned`).

### Sports screen (`sports_screen.dart`)
- **StatefulWidget** tracking `_selectedSport`. **setState()** on tap.
- **ListView.builder** creates video cards dynamically from local data.
- **Expanded** gives the list the remaining height. **Row** and **Column** for the header.

### Search screen (`search_screen.dart`)
- **TextField** + **TextEditingController**. `onChanged` calls **setState()** on every keystroke, so results update live.
- Search icon (`prefixIcon`), clear **IconButton** (`suffixIcon`), and a "No results found" empty state.
- `keyboardDismissBehavior` hides the keyboard when scrolling.

### Video player screen (`video_player_screen.dart`)
- **initState()** creates the `YoutubePlayerController` through `YoutubeService`. **dispose()** calls `close()`.
- **YoutubePlayerScaffold** handles full-screen mode. The `player` widget is placed inside our own **Scaffold**.
- **YoutubeValueBuilder** rebuilds the Play/Pause button when the player state changes, and shows an error banner if the video can't be embedded.
- `loadVideoById` + **setState()** loads a related video in the same player.
- **Navigator.pop** for back. **LayoutBuilder** for the side-by-side tablet layout. **Wrap** for chips.

### Profile screen (`profile_screen.dart`)
- **StatelessWidget** (static content). **CircleAvatar**, **Container**, **Divider**, **ConstrainedBox**.
- Logout calls **Navigator.pushNamedAndRemoveUntil(loginRoute, (route) => false)**, which **clears the navigation stack**.

### Reusable widgets
- `VideoCard` is a **StatelessWidget** with constructor parameters and an `onTap` callback. **Material + InkWell** give the ripple, **Expanded/Flexible** prevent overflow, and **Image.network** (in `NetworkThumbnail`) uses `loadingBuilder` and `errorBuilder` for graceful errors.
- `SportCategoryCard` uses **AnimatedContainer** for a smooth selection effect.

### Checklist of required fundamentals

| # | Fundamental | Where |
|---|---|---|
| 1 | StatelessWidget | `SportifyApp`, `ProfileScreen`, `VideoCard`, `FeaturedBanner` |
| 2 | StatefulWidget | Splash, Login, Main, Home, Sports, Search, VideoPlayer |
| 3 | MaterialApp | `main.dart` |
| 4 | Scaffold | Every screen |
| 5 | AppBar | Home, Sports, Search, Profile, Player |
| 6 | Container | Logo, banner, cards, chips |
| 7 | Column / Row | Everywhere |
| 8 | Stack | `SportifyLogo`, `FeaturedBanner`, `VideoCard` thumbnail |
| 9 | Padding / SizedBox | Everywhere |
| 10 | Expanded / Flexible | Splash, Sports list, `VideoCard` (`Flexible` in meta row) |
| 11 | ListView / ListView.builder | Home page (`ListView`), categories, Sports, Search, related videos |
| 12 | GridView.builder | Home trending grid |
| 13 | Image.network | `NetworkThumbnail` |
| 14 | Icon / IconButton | Bottom bar, password toggle, app bar actions, back button |
| 15 | TextField / TextFormField | Search / Login |
| 16 | Form + GlobalKey<FormState> | Login |
| 17 | TextEditingController | Login, Search |
| 18 | ElevatedButton / InkWell | Login, Watch Now, Play/Pause, Logout / cards |
| 19 | Navigator.push / pop | Open player / back from player and dialogs |
| 20 | Named routes | `/`, `/login`, `/main` in `main.dart` |
| 21 | setState() | Login, Home, Sports, Search, Main, Player |
| 22 | SnackBar | Login success/failure, logout |
| 23 | ThemeData | `main.dart` |
| 24 | MediaQuery / LayoutBuilder | Splash, Login, Banner / Home grid, Player |
| 25 | initState() / dispose() | initState: Splash, Player. dispose: Splash, Login, Search, Player |

**Note on security:** the login is hardcoded for demonstration only. A real app would check credentials on a secure server and never store passwords in code.


---

## New in this version: Sign Up and Live data

### Sign Up / Sign In (`signup_screen.dart`, `auth_service.dart`)
- **Sign Up** form: name, email, password, confirm password (validators, `Form` + `GlobalKey`). The new user is signed in automatically.
- Accounts are saved **on the phone** with `shared_preferences`. Passwords are stored as a SHA-256 hash (`crypto`), not plain text. There is no server, so an account only exists on the phone where it was created. This is a demo, not production security.
- The demo account `admin@sportify.com` / `sport123` still works and cannot be re-registered.
- The session is remembered: after sign-in, reopening the app skips Login (the splash calls `AuthService.restoreSession()`). Logout clears it and the navigation stack.
- Profile shows the signed-in user's name and email.

### Live tab (`live_screen.dart`, `player_detail_screen.dart`, `sports_api_service.dart`)
- Data comes from **TheSportsDB**, a free public sports database (free key `123`). It uses the `http` package and models `MatchModel` / `PlayerModel` (`fromJson`).
- **Matches**: fixtures and results from yesterday, today and tomorrow (football, basketball, cricket, motorsport, fighting, tennis) plus next Premier League and NBA games. Filter chips: All / Live / Today / Upcoming / Finished. Pull down to refresh.
- **Players**: featured stars, plus search by name (3+ letters). Tap a player for height, weight, nationality and biography.
- Loading spinners, error messages with a **Try again** button, and empty states are included.
- **Free-tier limits:** each request returns only a few results, and TheSportsDB gives true minute-by-minute live scores only on its paid plan. A match shows **LIVE** only if the API reports an in-progress status, so the Live filter is often empty. Everything else is real data.
- Video playback is still the embedded YouTube highlights.
- I did not use the Stremio add-on link you sent, because it lists streams of live broadcasts that are not licensed for re-distribution.

### Extra viva points
- `Future` / `async` / `await`, JSON decoding with `jsonDecode`, `Future.wait` for parallel requests, `try/catch` error handling.
- `DefaultTabController`, `TabBar`, `TabBarView`, `ChoiceChip`, `RefreshIndicator`, `AutomaticKeepAliveClientMixin`.
- Local storage with `shared_preferences`.
