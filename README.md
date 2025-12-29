# Local Business Discovery App

A comprehensive Swift command-line application designed to help users discover and support small, local businesses in their community.

## Table of Contents
- [Overview](#overview)
- [Features](#features)
- [UX Design & Rationale](#ux-design--rationale)
- [User Journey](#user-journey)
- [Accessibility Features](#accessibility-features)
- [Installation & Usage](#installation--usage)
- [Program Architecture](#program-architecture)
- [Advanced Features](#advanced-features)
- [Input Validation](#input-validation)
- [Data Storage](#data-storage)

## Overview

This application addresses the critical need to support local businesses by providing a platform where community members can:
- Discover local businesses organized by category
- Share and read authentic reviews
- Access special deals and coupons
- Build a personalized list of favorite businesses
- Generate analytical reports for business insights

The program demonstrates advanced Swift programming concepts including:
- Object-oriented design with proper encapsulation
- Complex data structures (arrays, lists, dictionaries)
- Input validation at multiple levels
- Intelligent pattern matching and Q&A systems
- Customizable reporting with data analysis

## Features

### Core Functionality

1. **Location-Based Discovery** ⭐ NEW
   - Enter zip code or city, state to find local businesses
   - Automatic distance calculation from your location
   - Sort businesses by distance (nearest first)
   - Filter businesses within a specific radius (miles)
   - Integration with Yelp Fusion API for real business data
   - Sample businesses include location data for testing

2. **Business Categories**
   - Organize businesses by type: Food & Dining, Retail & Shopping, Services, Entertainment, Health & Wellness
   - Filter and browse by category
   - Category-based search and reporting

3. **Review & Rating System**
   - Rate businesses from 1-5 stars
   - Leave detailed comments
   - Sort businesses by average rating
   - Sort businesses by number of reviews
   - View recent reviews for each business

4. **Favorites/Bookmarking**
   - Save favorite businesses to a personal list
   - Quick access to frequently visited businesses
   - Visual indicators for favorited businesses

5. **Deals & Coupons**
   - Display active special offers
   - Include discount codes when available
   - Show expiration dates
   - Filter valid deals automatically

6. **Bot Verification**
   - Math-based CAPTCHA system
   - Prevents automated bot activity
   - Required for user registration
   - Multiple attempt handling

7. **Interactive Q&A System**
   - Natural language question processing
   - Pattern matching for common queries
   - Intelligent responses about businesses
   - Examples: "What are the best rated businesses?", "Tell me about food businesses"

8. **Customizable Reports**
   - Filter by category
   - Sort by name, rating, review count, or distance
   - Include/exclude reviews and deals
   - Minimum rating filters
   - Export to text file
   - Summary statistics

## UX Design & Rationale

### Design Philosophy

The application follows a **user-centric design approach** that prioritizes:
- **Clarity**: Clear menu structure with numbered options
- **Efficiency**: Quick access to common tasks
- **Feedback**: Immediate confirmation of actions
- **Forgiveness**: Error handling with helpful messages
- **Consistency**: Uniform formatting and interaction patterns

### Design Decisions

1. **Menu-Driven Interface**
   - **Rationale**: Command-line interfaces can be overwhelming. A numbered menu system provides clear navigation paths and reduces cognitive load.
   - **Implementation**: Main menu with 9 primary options, sub-menus for complex operations

2. **Progressive Disclosure**
   - **Rationale**: Users shouldn't be overwhelmed with all information at once. Details are revealed on demand.
   - **Implementation**: List view shows summary, detail view shows full information

3. **Visual Hierarchy**
   - **Rationale**: Important information should stand out. Formatting helps users scan content quickly.
   - **Implementation**: Separators, headers, emoji indicators (⭐ for favorites, 💰 for deals)

4. **Error Prevention**
   - **Rationale**: Better to prevent errors than to fix them. Input validation happens before processing.
   - **Implementation**: Real-time validation with helpful error messages

5. **Confirmation & Feedback**
   - **Rationale**: Users need to know their actions succeeded or failed.
   - **Implementation**: Success (✅) and error (❌) indicators for all operations

## User Journey

### First-Time User Experience

1. **Welcome & Introduction**
   - User sees welcome message explaining app purpose
   - Feature overview provides context
   - Sets expectations for what's possible

2. **Registration & Verification**
   - User creates username (with validation feedback)
   - Bot verification challenge (simple math problem)
   - Immediate confirmation upon success

3. **Exploration Phase**
   - User browses sample businesses
   - Discovers categories and ratings
   - Learns about available features

4. **Engagement Phase**
   - User reads reviews
   - Checks out deals
   - Adds first favorite business

5. **Active Participation**
   - User writes first review
   - Uses Q&A to find specific information
   - Generates custom report

### Returning User Experience

1. **Quick Access**
   - User can immediately access favorites
   - Search for specific businesses
   - Check for new deals

2. **Advanced Usage**
   - Generate detailed reports
   - Use Q&A for complex queries
   - Manage multiple favorites

### User Journey Map

```
START
  ↓
Welcome Screen (Information)
  ↓
User Registration (Input + Validation)
  ↓
Bot Verification (Security)
  ↓
Main Menu (Navigation Hub)
  ↓
┌─────────────────────────────────────┐
│  User Choices (Parallel Paths)     │
├─────────────────────────────────────┤
│ • Browse → List → View Details      │
│ • Search → Results → View Details   │
│ • Add Review → Validation → Success │
│ • View Deals → Browse Offers        │
│ • Favorites → Add/Remove/View       │
│ • Q&A → Ask → Get Answer            │
│ • Report → Customize → Generate     │
└─────────────────────────────────────┘
  ↓
Continue or Exit
```

## Accessibility Features

### 1. **Keyboard Navigation**
   - All interactions use keyboard input
   - No mouse dependency
   - Tab-completion friendly commands

### 2. **Clear Text Formatting**
   - Consistent use of separators and headers
   - Readable line lengths (60 characters)
   - Visual indicators (⭐, ✅, ❌) for quick scanning

### 3. **Error Communication**
   - Descriptive error messages
   - Suggestions for correction
   - No cryptic error codes

### 4. **Input Flexibility**
   - Case-insensitive commands
   - Multiple command aliases (e.g., "1" or "list")
   - Accepts partial matches where appropriate

### 5. **Feedback Mechanisms**
   - Immediate confirmation of actions
   - Clear success/failure indicators
   - Progress indication in multi-step processes

### 6. **Readable Output**
   - Structured formatting
   - Consistent spacing
   - Grouped related information

### 7. **Help System**
   - Comprehensive help menu
   - Examples provided
   - Tips and best practices

### 8. **Validation Feedback**
   - Real-time input validation
   - Specific error messages
   - Guidance for correction

## Installation & Usage

### Requirements
- macOS with Swift installed (Swift 5.0+)
- Terminal/Command Line access

### Running the Application

1. **Navigate to the project directory:**
   ```bash
   cd /path/to/CP
   ```

2. **Optional: Set Yelp API Key for Real Business Data**
   ```bash
   export YELP_API_KEY='your-yelp-api-key-here'
   ```
   Get a free API key at: https://www.yelp.com/developers
   
   Note: The app works without an API key using sample data with location information.

3. **Compile and run:**
   ```bash
   swift main.swift
   ```

   Or make it executable:
   ```bash
   chmod +x main.swift
   swift main.swift
   ```

4. **First Run:**
   - Enter your zip code or city, state (e.g., "94102" or "San Francisco, CA")
   - Choose to fetch real businesses from Yelp API or use sample data
   - Complete user registration and verification
   - Start exploring local businesses!

### Usage Instructions

1. **Start the application** - The welcome screen will appear
2. **Enter your location** - Provide zip code (e.g., "94102") or city, state (e.g., "San Francisco, CA")
3. **Choose data source** - Select to fetch real businesses from Yelp API or use sample data
4. **Create a username** - Follow the validation rules (3-20 characters)
5. **Complete verification** - Solve the simple math problem
6. **Navigate the menu** - Use numbers (1-9) or command names
7. **Explore features** - Try different options to discover businesses
   - Sort by distance to find nearest businesses
   - Filter by radius to find businesses within X miles
   - View distance information for each business
8. **Get help** - Type '9' or 'help' anytime for assistance

### Example Commands

- `1` or `list` - Browse businesses
  - Option 5: Sort by distance (nearest first)
  - Option 6: Filter by radius (e.g., show businesses within 5 miles)
- `2` or `search` - Search for businesses
- `3` or `view` - See business details (includes distance from your location)
- `4` or `review` - Add a review
- `5` or `deals` - View special offers
- `6` or `favorites` - Manage favorites
- `7` or `qa` - Interactive Q&A
- `8` or `report` - Generate custom report (can sort by distance)
- `9` or `help` - Show help
- `0` or `exit` - Quit application

## Program Architecture

### Class Structure

```
LocalBusinessApp (Main Controller)
├── BusinessManager (Business Operations)
├── QASystem (Intelligent Q&A)
└── ReportGenerator (Report Creation)

Data Models:
├── Business (Core Entity)
│   ├── Reviews (Array)
│   └── Deals (Array)
├── User (User Entity)
│   └── favoriteBusinesses (Array of UUIDs)
├── Review (Value Type)
└── Deal (Value Type)

Utilities:
├── VerificationSystem (Bot Prevention)
├── InputValidator (Validation Logic)
└── Formatting Functions
```

### Key Design Patterns

1. **Model-View-Controller (MVC)**
   - Models: Business, User, Review, Deal
   - View: Console output formatting
   - Controller: LocalBusinessApp, BusinessManager

2. **Single Responsibility Principle**
   - Each class has a focused purpose
   - Separation of concerns

3. **Encapsulation**
   - Private properties where appropriate
   - Public interfaces for operations
   - Validation within models

## Advanced Features

### 1. Location-Based Features ⭐ NEW

The app now includes comprehensive location functionality:

- **Location Input**: Accepts zip codes or city, state format
- **Distance Calculation**: Uses Haversine formula for accurate distance calculation
- **Distance Sorting**: Sort businesses by proximity to user
- **Radius Filtering**: Find businesses within a specific radius
- **Yelp API Integration**: Fetch real businesses from Yelp Fusion API
- **Location Display**: Shows distance in miles for each business

**Location Features:**
- Enter zip code (e.g., "94102") or city, state (e.g., "San Francisco, CA")
- All businesses display distance from your location
- Sort by distance to find nearest businesses
- Filter by radius (e.g., "show businesses within 5 miles")
- Works with both real API data and sample data

### 2. Intelligent Q&A System

The Q&A system uses pattern matching to understand natural language questions:

- **Pattern Recognition**: Identifies keywords like "best", "top", "rating", "category"
- **Context Awareness**: Understands relationships between concepts
- **Response Generation**: Provides relevant, helpful answers
- **Extensibility**: Easy to add new patterns and responses

**Example Interactions:**
- "What are the best rated businesses?" → Returns top-rated business
- "Tell me about food businesses" → Returns food category information
- "Are there any deals?" → Lists businesses with active deals

### 3. Customizable Reporting

Reports can be customized along multiple dimensions:

- **Category Filtering**: Focus on specific business types
- **Sorting Options**: Name, rating, review count, or distance
- **Content Selection**: Include/exclude reviews and deals
- **Rating Filters**: Minimum rating thresholds
- **Export Capability**: Save reports to text files
- **Location Data**: Reports include distance information

### 4. Complex Data Structures

The application uses sophisticated data organization:

- **Arrays**: Business lists, reviews, deals, favorites
- **Enumerations**: Business categories with associated values
- **Computed Properties**: Average ratings, review counts, distances
- **UUIDs**: Unique identification for entities
- **Optionals**: Safe handling of missing data (location, phone, etc.)
- **Geographic Data**: Latitude, longitude, zip codes for location-based features

## Input Validation

### Syntactical Validation

Validates the **form** of input:

1. **Username**
   - Must be non-empty
   - Only alphanumeric characters and underscores
   - Length constraints (3-20 characters)

2. **Rating**
   - Must be a valid integer
   - Range check (1-5)

3. **Phone Numbers**
   - Only digits, spaces, dashes, parentheses
   - Length validation (7-15 digits)

4. **Text Fields**
   - Non-empty after trimming whitespace
   - Appropriate length constraints

5. **Zip Codes**
   - Must contain numbers
   - Valid US zip code format (5 digits or 5+4 format)
   - Accepts city, state format as alternative

### Semantic Validation

Validates the **meaning** of input:

1. **Business Names**
   - Must be meaningful (non-empty)
   - Context-appropriate

2. **Ratings**
   - Must be in valid range (1-5 stars)
   - Appropriate for review context

3. **Verification Answers**
   - Must match correct answer
   - Prevents bot access

4. **Business Existence**
   - Checks if business exists before operations
   - Prevents invalid references

5. **Location Data**
   - Validates zip code format
   - Ensures location is provided before business search
   - Validates coordinate ranges for latitude/longitude

### Validation Flow

```
User Input
  ↓
Syntactical Check (Format)
  ↓
  ├─ Invalid → Show Error → Retry
  └─ Valid → Semantic Check (Meaning)
            ↓
            ├─ Invalid → Show Error → Retry
            └─ Valid → Process → Success
```

## Data Storage

### In-Memory Storage

The application uses in-memory data structures:

- **Businesses Array**: Stores all business objects
- **User Object**: Current session user with favorites
- **Nested Structures**: Reviews and deals within businesses

### Data Relationships

```
User
  └── favoriteBusinesses: [UUID] → Business.id

Business
  ├── reviews: [Review]
  └── deals: [Deal]

Review
  └── userId: String → User.id
```

### Variable Scope

- **Class-level**: Businesses, current user (private)
- **Method-level**: Temporary variables for operations
- **Computed Properties**: Derived values (averageRating)
- **Constants**: Configuration values

### Data Persistence (Future Enhancement)

While currently in-memory, the architecture supports:
- Codable conformance for all models
- JSON encoding/decoding capability
- File-based persistence ready for implementation

## Code Quality

### Comments

- **Header Comments**: File purpose and creation info
- **Section Markers**: MARK comments for organization
- **Inline Comments**: Complex logic explanations
- **Documentation**: Function and property descriptions

### Best Practices

- **Naming Conventions**: Clear, descriptive names
- **Error Handling**: Comprehensive validation
- **Code Organization**: Logical grouping with MARK comments
- **Type Safety**: Strong typing throughout
- **Immutability**: Value types where appropriate

## Example Usage Scenarios

### Scenario 1: Finding a Restaurant

1. User starts app and completes registration
2. Types `1` to list businesses
3. Selects category "Food & Dining"
4. Views details of "Bella's Italian Kitchen"
5. Reads reviews and checks deals
6. Adds to favorites for later

### Scenario 2: Leaving a Review

1. User searches for "Corner Cafe"
2. Views business details
3. Types `4` to add review
4. Enters rating (5 stars)
5. Writes comment about experience
6. Receives confirmation

### Scenario 3: Using Q&A

1. User types `7` for Q&A
2. Asks "What are the best rated businesses?"
3. System identifies pattern and responds
4. User asks follow-up questions
5. Types "back" to return to menu

### Scenario 4: Generating Report

1. User types `8` for report generator
2. Selects "Food & Dining" category
3. Chooses "Rating" sort option
4. Includes reviews and deals
5. Sets minimum rating to 4.0
6. Views comprehensive report
7. Saves report to file

## Future Enhancements

Potential improvements for future versions:

1. **Data Persistence**: Save businesses and reviews to file/database
2. **User Accounts**: Multiple users with saved preferences
3. **Advanced Search**: Filter by multiple criteria simultaneously
4. **Business Owner Features**: Allow businesses to manage their listings
5. **Recommendation Engine**: Suggest businesses based on preferences
6. **Location Services**: Filter by proximity (if location data added)
7. **Review Moderation**: Flag inappropriate content
8. **Statistics Dashboard**: Visual analytics for business owners

## Conclusion

This Local Business Discovery App demonstrates:

- ✅ Advanced Swift programming concepts
- ✅ Comprehensive feature set addressing the problem
- ✅ Thoughtful UX design with clear rationale
- ✅ Complete user journey mapping
- ✅ Accessibility considerations
- ✅ Intelligent features (Q&A system)
- ✅ Multi-level input validation
- ✅ Complex data structures
- ✅ Customizable output reports
- ✅ Well-documented, maintainable code

The application successfully addresses the goal of helping users discover and support local businesses while providing an intuitive, accessible, and feature-rich experience.

---

**Created with Swift** | **Supporting Local Businesses** | **Building Community Connections**

