# SpotRead

SpotRead is a SwiftUI iOS reading app that turns long text into short, finishable reading cards. The goal is to make reading feel lighter and more repeatable by breaking articles, notes, or book excerpts into small chunks that are easier to complete during short focus sessions.

## What It Does

- Authenticates users with Firebase email/password login and Google Sign-In
- Imports content from plain text files and PDFs
- Includes a bundled sample text file (`pg11.txt`) for quick testing
- Splits imported text into readable card-sized segments using Apple's `NaturalLanguage` framework
- Lets users read cards one at a time with swipe-based navigation and session timing
- Tracks completion, focus time, and lightweight achievement progress
- Provides profile and reading settings screens

## Current Product Status

Working now:

- Login and registration
- Google Sign-In
- Text and PDF import
- Card deck generation from imported text
- Reading flow with progress and completion summary
- Local progress tracking in app state

Planned or partially implemented:

- Link import
- Scan/camera import
- Audio/video import
- Smarter review scheduling
- Real AI-backed image prompt and voice guide generation

## Tech Stack

- SwiftUI
- Firebase Auth
- Google Sign-In
- PDFKit
- NaturalLanguage
- Xcode project with Swift Package Manager dependencies

## Project Structure

```text
SpotRead/
├── README.md
├── SpotRead-Info.plist
├── SpotRead.xcodeproj
├── SpotRead/
│   ├── SpotReadApp.swift
│   ├── ContentView.swift
│   ├── AppState.swift
│   ├── Models.swift
│   ├── Services.swift
│   ├── SampleData.swift
│   ├── PreviewSupport.swift
│   ├── Services/
│   │   └── FirebaseAuthService.swift
│   ├── Views/
│   │   ├── AuthView.swift
│   │   ├── LibraryView.swift
│   │   ├── CardReaderView.swift
│   │   ├── ReadingSummaryView.swift
│   │   ├── ProfileView.swift
│   │   ├── SettingsView.swift
│   │   └── AppOverviewView.swift
│   └── pg11.txt
```

## How Card Generation Works Today

The current deck generation flow is local and rule-based, not LLM-based.

- `NLTokenizerTextSegmentationService` splits text by sentence first
- Long sentences may be broken into smaller clauses
- If sentence boundaries are weak, the app falls back to paragraphs or word chunks
- `MockCardGenerationService` converts the first few segments into reading cards

This makes the app usable without a custom backend, but it also means summaries and card titles are still basic.

## Setup

### Requirements

- macOS with Xcode installed
- iOS simulator or device supported by the project target
- A Firebase project if you want working authentication with your own credentials

### Run Locally

1. Open `/Users/eliiiiiii/Documents/fcu/ios/2026iOSApp/SpotRead/SpotRead.xcodeproj` in Xcode.
2. Let Swift Package Manager resolve dependencies.
3. Make sure `GoogleService-Info.plist` inside the app folder matches your Firebase project if you are using your own backend configuration.
4. Build and run the `SpotRead` scheme.

## Notes

- The app UI currently mixes Traditional Chinese with some English labels.
- App state is held in memory through `ADHDAppState`; persistent local storage is not implemented yet.
- Some internal type names still use the old `ADHD` naming and can be cleaned up later without changing the current filename structure.

## Next Good Improvements

- Rename remaining internal `ADHD*` Swift types to `SpotRead*`
- Persist decks, settings, and reading history locally
- Replace mock card generation with a stronger summarization pipeline
- Add link, scan, and media ingestion
- Expand the review loop into a real spaced-repetition system
