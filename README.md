# Rick and Morty Character Browser

A SwiftUI iOS application that fetches and displays characters from the Rick and Morty API with pagination, search functionality, and detailed character views.

## Features

- **Character List Screen**
  - Paginated list of characters (20 per page)
  - Infinite scroll pagination
  - Search functionality with debouncing
  - Error handling with retry mechanism
  - Empty state handling
  - Pull-to-refresh support
  - Displays character name, image, and species

- **Character Detail Screen**
  - Detailed view of selected character
  - Displays name, image, species, and status
  - Clean, modern UI design

## Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Building and Running

1. **Clone the repository**
   ```bash
   git clone https://github.com/MeRabah/RickAndMorty_yassir.git
   cd RickAndMorty_yassir
   ```

2. **Open the project**
   - Open `RickAndMortyApp.xcodeproj` in Xcode
   - Or create a new Xcode project and add all the Swift files from the `RickAndMortyApp` directory

3. **Build and Run**
   - Select a simulator or connected device
   - Press `Cmd + R` or click the Run button
   - The app will launch and start fetching characters

## Project Structure

```
RickAndMortyApp/
├── RickAndMortyAppApp.swift          # App entry point
├── ContentView.swift                  # Root view
├── Models/
│   └── Character.swift                # Data models
├── Services/
│   └── APIService.swift               # API service layer
├── ViewModels/
│   └── CharacterListViewModel.swift   # ViewModel for character list
└── Views/
    ├── CharacterListView.swift        # Character list screen
    └── CharacterDetailView.swift      # Character detail screen

RickAndMortyAppTests/
├── CharacterListViewModelTests.swift  # ViewModel unit tests
└── APIServiceTests.swift              # API service unit tests
```

## Architecture

### MVVM (Model-View-ViewModel) Pattern

The application follows the MVVM architecture pattern:

- **Models**: Data structures representing the API response (`Character`, `CharacterResponse`)
- **Views**: SwiftUI views that display the UI (`CharacterListView`, `CharacterDetailView`)
- **ViewModels**: Business logic and state management (`CharacterListViewModel`)
- **Services**: Network layer abstraction (`APIService`)

### Key Design Decisions

1. **Protocol-Oriented Programming**
   - `APIServiceProtocol` allows for easy testing and dependency injection
   - ViewModels accept protocol types, enabling mock implementations in tests

2. **Async/Await**
   - Modern Swift concurrency for network calls
   - Clean, readable asynchronous code without callback hell

3. **Error Handling**
   - Custom `APIError` enum for type-safe error handling
   - User-friendly error messages displayed in the UI
   - Retry mechanism for failed requests

4. **Pagination Strategy**
   - Infinite scroll with automatic loading when user approaches the end
   - Efficient memory usage by appending new pages
   - Search resets pagination to page 1

5. **Search Debouncing**
   - 0.5 second delay before executing search
   - Prevents excessive API calls while user is typing
   - Cancels previous search tasks when new input arrives

6. **State Management**
   - `@StateObject` for ViewModel lifecycle management
   - `@Published` properties for reactive UI updates
   - `@MainActor` ensures UI updates on main thread

## Testing

Unit tests are included for:
- `CharacterListViewModel`: Tests loading, error handling, and search functionality
- `APIService`: Tests API calls and URL construction

To run tests:
1. Open the project in Xcode
2. Press `Cmd + U` or go to Product → Test
3. View test results in the Test Navigator

## Assumptions and Decisions

1. **API Endpoint**: Using the public Rick and Morty API at `https://rickandmortyapi.com/api/character`
2. **Pagination**: Loading 20 characters per page (API default)
3. **Search**: Server-side search using the API's `name` query parameter
4. **Image Loading**: Using SwiftUI's `AsyncImage` for simple, built-in image loading
5. **Error Handling**: Displaying user-friendly error messages with retry option
6. **Empty States**: Showing helpful messages when no characters are found
7. **iOS Version**: Targeting iOS 17.0+ to use latest SwiftUI features
8. **No External Dependencies**: Using only Apple's native frameworks for simplicity and maintainability

## Git Strategy

The project follows good Git practices:
- Clear, descriptive commit messages
- Logical grouping of related changes
- Separate commits for features, tests, and documentation

## Future Improvements

- Add caching layer for offline support
- Implement image caching for better performance
- Add character filtering by status or species
- Implement favorites/bookmarks feature
- Add unit tests for Views using SwiftUI testing framework
- Add UI tests for end-to-end scenarios
- Implement dark mode optimizations
- Add accessibility improvements

## License

Created for Yassir Take-Home Test

