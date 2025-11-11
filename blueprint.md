
# ASU Parking Spot Notifier App Blueprint

## Overview

This document outlines the architecture and features of the ASU Parking Spot Notifier App, a real-time tool for ASU students to find and share available parking spots on campus. The app uses Flutter for the frontend and Firebase for the backend, providing a seamless and responsive user experience.

## Implemented Features

### Style and Design
*   **Color Scheme**:
    *   Primary: ASU Maroon (#8C1D40)
    *   Secondary: Gold/Amber (#FFC627)
    *   Background: Light grey (#F5F5F5)
    *   Cards: White with shadows and color-coded urgency (green, orange, red)
*   **UI Components**:
    *   **AppBar**: "🅿️ ASU Parking Finder" title, ASU Maroon background.
    *   **Location Filter**: Dropdown menu to filter by parking lot.
    *   **Parking Spots List**: Real-time list of available spots with countdown timers.
    *   **Floating Action Button**: Gold/Amber button with a car icon to open the "add spot" dialog.
    *   **Add Spot Dialog**: A form to post a new available parking spot.
    *   **Cards**: Material Design cards with elevation, rounded corners, and clear information hierarchy.

### App Functionality
*   **Post Available Spot**: Students can post a parking spot they are leaving, specifying the building, spot number, and time until departure.
*   **Real-time List**: The app displays a real-time list of available parking spots, automatically updating as new spots are added or expire.
*   **Location Filter**: Users can filter the list to show spots in a specific parking lot.
*   **Countdown Timer**: Each spot has a countdown timer showing how much time is left until the spot is vacant.
*   **Auto-delete**: Spots are automatically removed from the list when the countdown timer expires.
*   **Firebase Integration**: The app is fully integrated with Firestore for real-time data storage and retrieval.

## Current Request

The user has requested the creation of a complete Flutter app for an ASU campus parking spot finder. All the requirements for this initial version have been implemented in the `lib/main.dart` file.

### Plan and Steps for Current Request

1.  **DONE** - Replace all content in `lib/main.dart` with the new app code.
2.  **DONE** - Implement all core features as specified.
3.  **DONE** - Set up the Firestore database structure as required.
4.  **DONE** - Adhere to all UI design requirements, including the ASU color scheme and app structure.
5.  **DONE** - Implement all technical requirements, including the main function, StreamBuilder logic, countdown timer, and "add spot" function.
6.  **DONE** - Add necessary dependencies (`firebase_core`, `cloud_firestore`) to `pubspec.yaml`.
7.  **DONE** - Ensure the app is fully functional and meets all additional requirements for error handling, user experience, and performance.
