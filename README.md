# Lucknow Water Bowl Drive - iOS App

iOS app for tracking water bowl distributions for street animals in Lucknow.

## Features

- **Dashboard**: View distribution statistics and recent activity
- **Drives**: Create and manage distribution drives
- **Record Distribution**: Capture photos, GPS coordinates, and details at each location
- **Route Planner**: Enter addresses, geocode them, and get an optimized route shown on MapKit
- **Gallery**: Browse all distribution photos

## Tech Stack

- SwiftUI (iOS 16+)
- MVVM Architecture
- URLSession for networking
- MapKit for maps
- CoreLocation for GPS
- PhotosUI / AVFoundation for camera

## Setup

1. Open Xcode (15.0 or later)
2. Create a new iOS App project:
   - Product Name: `LucknowWaterBowl`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum Deployment: iOS 16.0
3. Delete the auto-generated files and copy all files from the `LucknowWaterBowl/` folder into the project
4. Update `Config.swift` with your backend URL
5. Build and run

## Backend Connection

Update the `baseURL` in `Config.swift` to point to your FastAPI backend:
- For simulator: `http://localhost:8000`
- For physical device: Use your machine's local IP (e.g., `http://192.168.1.x:8000`)

## Permissions

The app requires:
- Camera access (for capturing bowl/owner photos)
- Location access (for GPS coordinates at distribution sites)
- Photo library access (for selecting existing photos)

These are configured in `Info.plist`.
