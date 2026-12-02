My Anime App

Project Overview

My Anime App is a Flutter application that allows users to browse upcoming anime, search for anime, and manage their favorite anime.

The application uses the Kitsu API to retrieve anime data and SharedPreferences to store user accounts and favorites locally.

Features

Part A – Networking

* Anime data retrieved using the Kitsu API.
* Null-safe Anime model.
* Centralized Dio API client.
* Custom API error handling.
* Pagination with a page size of 20.
* Pull-to-refresh functionality.
* Loading indicators and retry handling.
* API error testing for invalid page limits.

Part B – Authentication and Favorites

* User signup and login.
* Multiple local user accounts.
* Logout functionality.
* Persistent login using SharedPreferences.
* Account-specific favorite anime.
* Search anime by title.
* Empty search results message.
* Favorites loaded using a single API request.

Part C – Navigation and State Management

* GoRouter navigation.
* Normal GoRoute navigation without ShellRoute.
* Using context.go(), context.push(), and context.pop().
* Testing Home page lifecycle using initState().
* Using callbacks to refresh Home favorites after changes.

Technologies Used

* Flutter
* Dart
* Dio
* GoRouter
* SharedPreferences
* Kitsu API

Project Structure

* anime.dart – Anime model.
* anime_service.dart – API requests and data handling.
* api_client.dart – Centralized Dio configuration.
* api_exception.dart – API error handling.
* auth_service.dart – Authentication and local favorites.
* home_page.dart – Home, search, and pagination.
* fav_page.dart – Favorite anime.
* login_page.dart – Login screen.
* signup_page.dart – Signup screen.
* router.dart – Application navigation.

How to Run

1. Clone the repository.
2. Open the project in VS Code or Android Studio.
3. Run:

flutter pub get
flutter run

Testing

* Tested login and signup.
* Tested multiple accounts.
* Tested account-specific favorites.
* Tested anime search.
* Tested pagination and pull-to-refresh.
* Tested offline error handling and retry.
* Tested navigation and state management.
* Verified the project using flutter analyze.

Notes

This project was developed as a Flutter coursework assignment. User accounts and favorites are stored locally using SharedPreferences.
