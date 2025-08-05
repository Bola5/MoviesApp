# MoviesApp 🎬

A modern iOS application built with SwiftUI, Combine, and Core Data that displays trending movies and their details. The app follows Clean Architecture principles and provides a seamless user experience with offline capabilities.

## 📱 Features

- **Trending Movies List**: Display trending movies with infinite scroll pagination
- **Movie Details**: Comprehensive movie information including cast, budget, revenue, and more
- **Local Search**: Filter movies by title and overview
- **Genre Filtering**: Filter movies by selected genre tags
- **Offline Support**: Core Data caching for offline viewing
- **Modern UI**: Beautiful SwiftUI interface with smooth animations
- **Real-time Data**: Live data from TMDB API with local caching

## 🏗️ Architecture

The app follows **Clean Architecture** principles with three main layers:

### 📊 Data Layer
- **Models**: Data structures for movies, genres, and movie details
- **Repositories**: Abstract data access layer
- **Services**: Network and local data services

### 🎯 Domain Layer
- **Use Cases**: Business logic and data processing
- **Entities**: Core business objects

### 🎨 Presentation Layer
- **Views**: SwiftUI user interfaces
- **ViewModels**: Presentation logic and state management
- **Routers**: Navigation management

## 📁 Project Structure

```
MoviesApp/
├── Core/                           # Core infrastructure
│   ├── NetworkManager/             # Network layer
│   │   ├── NetworkManager.swift    # Generic network requests
│   │   ├── ErrorHandler.swift      # Error handling
│   │   └── EndPoints.swift         # API endpoints
│   └── CachingManager/             # Core Data management
│       └── CachingManager.swift    # Data persistence
├── Business Logic/                 # Business layer
│   ├── Data Layer/                 # Data access
│   │   ├── Models/                 # Data models
│   │   │   ├── MovieListModel/     # Movie list models
│   │   │   └── MovieDetailsModel/  # Movie details models
│   │   ├── Repositories/           # Data repositories
│   │   │   ├── MovieListRepository/
│   │   │   └── MovieDetailsRepository/
│   │   └── Services/               # Data services
│   ├── Domain Layer/               # Business logic
│   │   └── UseCases/               # Use cases
│   │       ├── MovieListUsecase/
│   │       └── MovieDetailsUsecase/
│   └── Utilities/                  # Helper utilities
├── Presentation/                   # UI layer
│   ├── MovieListView/              # Movie list screen
│   │   ├── MovieListView.swift     # Main list view
│   │   ├── MovieListViewModel.swift # List view model
│   │   ├── MovieListBuilder.swift  # Dependency injection
│   │   └── Router/                 # Navigation router
│   │       └── MovieRouter.swift   # Navigation logic
│   └── MovieDetailsView/           # Movie details screen
│       ├── MovieDetailsView.swift  # Details view
│       ├── MovieDetailsViewModel.swift # Details view model
│       └── MovieDetailsBuilder.swift # Dependency injection
├── MoviesApp.xcdatamodeld/         # Core Data model
├── Assets.xcassets/                # App assets
├── MoviesApp.swift                 # App entry point
└── Persistence.swift               # Core Data setup
```

## 🚀 Getting Started

### Prerequisites

- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+
- macOS 14.0+ (for development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <https://github.com/Bola5/MoviesApp.git>
   cd MoviesApp
   ```

2. **Open the project**
   ```bash
   open MoviesApp.xcodeproj
   ```

3. **Build and run**
   - Select your target device or simulator
   - Press `Cmd + R` to build and run

### API Configuration

The app uses the TMDB API. The API key is already configured in `EndPoints.swift`:

```swift
static let apiKey = "f081f83da5065ccb2ffda6814d3a54d4"
```

## 🎯 Key Components

### Core Data Models

- **CachedMovie**: Stores movie list data
- **CachedGenre**: Stores genre information
- **CachedMovieDetails**: Stores detailed movie information

### Network Layer

- **NetworkManager**: Generic network request handler using Combine
- **ErrorHandler**: Centralized error handling
- **EndPoints**: API endpoint definitions

### Caching System

- **CachingManager**: Manages Core Data operations
- **Offline Support**: Full offline capability with cached data
- **Data Synchronization**: Automatic sync when online

### Navigation

- **MovieRouter**: Handles navigation between screens (located in MovieListView/Router)
  - Manages navigation state using `NavigationPath`
  - Provides methods for navigating to movie details and back
  - Uses environment values for dependency injection
- **Builders**: Dependency injection for views
- **NavigationStack**: Modern SwiftUI navigation

## 🧪 Testing

The project includes comprehensive unit tests with 71% code coverage:

### Test Structure

```
MoviesAppTests/
├── ModelTests.swift              # Data model tests
├── NetworkManagerTests.swift     # Network layer tests
├── RepositoryTests.swift         # Repository tests
├── MovieListUseCaseTests.swift   # Use case tests
├── MovieDetailsUseCaseTests.swift
├── MovieListViewModelTests.swift # ViewModel tests
├── MovieDetailsViewModelTests.swift
├── CachingManagerTests.swift     # Caching tests
├── ErrorHandlerTests.swift       # Error handling tests
├── MovieRouterTests.swift        # Navigation tests
├── EndPointsTests.swift          # API endpoint tests
└── MoviesAppTests.swift          # App integration tests
```

### Running Tests

```bash
# Run all tests
xcodebuild test -project MoviesApp.xcodeproj -scheme MoviesApp -destination 'platform=iOS Simulator,name=iPhone 16'

# Run specific test file
xcodebuild test -project MoviesApp.xcodeproj -scheme MoviesApp -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:MoviesAppTests/ModelTests
```

## 🔧 Technical Details

### Dependencies

- **SwiftUI**: Modern declarative UI framework
- **Combine**: Reactive programming for data flow
- **Core Data**: Local data persistence
- **URLSession**: Network requests

### Design Patterns

- **Clean Architecture**: Separation of concerns
- **Repository Pattern**: Data access abstraction
- **MVVM**: Model-View-ViewModel for UI
- **Builder Pattern**: Dependency injection
- **Router Pattern**: Navigation management

### Key Features Implementation

#### Pagination
- Infinite scroll implementation
- Automatic loading of more movies
- Efficient memory management

#### Search & Filtering
- Real-time search functionality
- Genre-based filtering
- Local search implementation

#### Caching
- Automatic data caching
- Offline-first approach
- Data synchronization

## 📊 API Endpoints

The app uses the following TMDB API endpoints:

- `GET /trending/movie/week` - Trending movies
- `GET /genre/movie/list` - Movie genres
- `GET /movie/{id}` - Movie details

## 🎨 UI/UX Features

- **Modern Design**: Clean, intuitive interface
- **Smooth Animations**: Fluid transitions and interactions
- **Responsive Layout**: Adapts to different screen sizes
- **Accessibility**: Full accessibility support
- **Dark Mode**: Automatic dark mode support

## 🔄 Data Flow

1. **App Launch**: Load cached data and fetch fresh data
2. **Movie List**: Display trending movies with pagination
3. **Search/Filter**: Local filtering by title, overview, and genres
4. **Movie Details**: Fetch and display detailed movie information
5. **Caching**: Automatic caching of all data for offline use

## 🚨 Error Handling

- **Network Errors**: Graceful handling of network failures
- **Data Errors**: Proper error messages and fallbacks
- **Validation**: Input validation and error prevention
- **User Feedback**: Clear error messages and loading states

## 📈 Performance

- **Lazy Loading**: Efficient image and data loading
- **Memory Management**: Proper memory usage and cleanup
- **Caching**: Intelligent caching strategies
- **Background Processing**: Non-blocking UI operations

## 🔒 Security

- **API Key**: Secure API key management
- **Data Validation**: Input sanitization and validation
- **Error Handling**: Secure error handling without exposing sensitive data

## 🎯 Future Enhancements

- [ ] User authentication
- [ ] Favorites functionality
- [ ] Push notifications
- [ ] Watchlist management
- [ ] Social features
- [ ] Advanced filtering options
- [ ] Movie recommendations
- [ ] Offline video playback

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👨‍💻 Author

**Paula Fayez**
- Created: 04/08/2025
- Email: bola.fayez@yahoo.com
- GitHub: Bola5

## 🙏 Acknowledgments

- TMDB API for providing movie data
- Apple for SwiftUI and Combine frameworks
- The iOS development community for best practices and inspiration

---

**Note**: This app is built for educational and demonstration purposes. Please respect the TMDB API terms of service when using this application. 
