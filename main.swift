//
//  Local Business Discovery App
//  A comprehensive tool to discover and support small, local businesses
//
//  Created for community engagement and local business support
//

import Foundation
import CoreLocation

// MARK: - Data Models

/// Represents a business category for organizing businesses
enum BusinessCategory: String, CaseIterable {
    case food = "Food & Dining"
    case retail = "Retail & Shopping"
    case services = "Services"
    case entertainment = "Entertainment"
    case health = "Health & Wellness"
    
    /// Returns a formatted string for display
    var displayName: String {
        return self.rawValue
    }
}

/// Represents a user review with rating and comment
struct Review: Codable, Comparable {
    let id: UUID
    let userId: String
    let rating: Int  // 1-5 stars
    let comment: String
    let date: Date
    
    /// Allows sorting reviews by date (newest first)
    static func < (lhs: Review, rhs: Review) -> Bool {
        return lhs.date > rhs.date
    }
    
    /// Validates that rating is within acceptable range
    var isValid: Bool {
        return rating >= 1 && rating <= 5 && !comment.trimmingCharacters(in: .whitespaces).isEmpty
    }
}

/// Represents a special deal or coupon offered by a business
struct Deal: Codable {
    let id: UUID
    let title: String
    let description: String
    let discount: String  // e.g., "20% off", "$5 off"
    let validUntil: Date
    let code: String?  // Optional coupon code
    
    /// Checks if deal is still valid
    var isValid: Bool {
        return Date() <= validUntil
    }
    
    /// Formats deal for display
    func formattedDescription() -> String {
        var result = "\(title)\n"
        result += "  Description: \(description)\n"
        result += "  Discount: \(discount)\n"
        if let code = code {
            result += "  Code: \(code)\n"
        }
        result += "  Valid until: \(formatDate(validUntil))"
        return result
    }
}

/// Represents a local business with all its information
class Business: Codable, Identifiable {
    let id: UUID
    var name: String
    var category: BusinessCategory
    var address: String
    var phone: String?
    var description: String
    var reviews: [Review]
    var deals: [Deal]
    var isVerified: Bool  // For business verification
    var latitude: Double?  // Location coordinates
    var longitude: Double?
    var zipCode: String?  // Zip code for location-based search
    var distance: Double?  // Distance from user in miles (computed)
    
    /// Computed property for average rating
    var averageRating: Double {
        guard !reviews.isEmpty else { return 0.0 }
        let sum = reviews.reduce(0) { $0 + $1.rating }
        return Double(sum) / Double(reviews.count)
    }
    
    /// Computed property for review count
    var reviewCount: Int {
        return reviews.count
    }
    
    /// Initializer with validation
    init(id: UUID = UUID(), name: String, category: BusinessCategory, address: String, 
         phone: String? = nil, description: String, isVerified: Bool = false,
         latitude: Double? = nil, longitude: Double? = nil, zipCode: String? = nil) {
        // Semantic validation: ensure name and address are not empty
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            fatalError("Business name cannot be empty")
        }
        guard !address.trimmingCharacters(in: .whitespaces).isEmpty else {
            fatalError("Business address cannot be empty")
        }
        
        self.id = id
        self.name = name
        self.category = category
        self.address = address
        self.phone = phone
        self.description = description
        self.reviews = []
        self.deals = []
        self.isVerified = isVerified
        self.latitude = latitude
        self.longitude = longitude
        self.zipCode = zipCode
        self.distance = nil
    }
    
    /// Calculates distance from given coordinates using Haversine formula
    func calculateDistance(fromLatitude lat: Double, longitude lon: Double) -> Double? {
        guard let businessLat = latitude, let businessLon = longitude else {
            return nil
        }
        
        let earthRadius: Double = 3959.0 // Earth radius in miles
        
        let lat1Rad = lat * .pi / 180.0
        let lat2Rad = businessLat * .pi / 180.0
        let deltaLat = (businessLat - lat) * .pi / 180.0
        let deltaLon = (businessLon - lon) * .pi / 180.0
        
        let a = sin(deltaLat / 2) * sin(deltaLat / 2) +
                cos(lat1Rad) * cos(lat2Rad) *
                sin(deltaLon / 2) * sin(deltaLon / 2)
        let c = 2 * atan2(sqrt(a), sqrt(1 - a))
        
        let distance = earthRadius * c
        self.distance = distance
        return distance
    }
    
    /// Adds a review with validation
    func addReview(_ review: Review) -> Bool {
        guard review.isValid else {
            return false
        }
        reviews.append(review)
        return true
    }
    
    /// Adds a deal with validation
    func addDeal(_ deal: Deal) -> Bool {
        guard deal.isValid else {
            return false
        }
        deals.append(deal)
        return true
    }
}

/// Represents a user of the application
class User: Codable {
    let id: String
    var username: String
    var favoriteBusinesses: [UUID]  // Array of business IDs
    var isVerified: Bool  // Bot verification status
    
    init(id: String = UUID().uuidString, username: String, isVerified: Bool = false) {
        // Semantic validation: username must be non-empty
        guard !username.trimmingCharacters(in: .whitespaces).isEmpty else {
            fatalError("Username cannot be empty")
        }
        
        self.id = id
        self.username = username
        self.favoriteBusinesses = []
        self.isVerified = isVerified
    }
    
    /// Adds a business to favorites if not already present
    func addFavorite(_ businessId: UUID) -> Bool {
        if !favoriteBusinesses.contains(businessId) {
            favoriteBusinesses.append(businessId)
            return true
        }
        return false
    }
    
    /// Removes a business from favorites
    func removeFavorite(_ businessId: UUID) -> Bool {
        if let index = favoriteBusinesses.firstIndex(of: businessId) {
            favoriteBusinesses.remove(at: index)
            return true
        }
        return false
    }
    
    /// Checks if a business is favorited
    func isFavorite(_ businessId: UUID) -> Bool {
        return favoriteBusinesses.contains(businessId)
    }
}

// MARK: - Business Manager

/// Main manager class that handles all business operations
class BusinessManager {
    private var businesses: [Business]
    private var currentUser: User?
    
    init() {
        self.businesses = []
        self.currentUser = nil
    }
    
    /// Adds a new business to the system
    func addBusiness(_ business: Business) {
        businesses.append(business)
    }
    
    /// Gets all businesses, optionally filtered by category
    func getBusinesses(category: BusinessCategory? = nil) -> [Business] {
        if let category = category {
            return businesses.filter { $0.category == category }
        }
        return businesses
    }
    
    /// Sorts businesses by average rating (highest first)
    func sortByRating(_ businesses: [Business]) -> [Business] {
        return businesses.sorted { $0.averageRating > $1.averageRating }
    }
    
    /// Sorts businesses by number of reviews (most reviewed first)
    func sortByReviewCount(_ businesses: [Business]) -> [Business] {
        return businesses.sorted { $0.reviewCount > $1.reviewCount }
    }
    
    /// Sorts businesses alphabetically by name
    func sortByName(_ businesses: [Business]) -> [Business] {
        return businesses.sorted { $0.name < $1.name }
    }
    
    /// Finds a business by ID
    func findBusiness(byId id: UUID) -> Business? {
        return businesses.first { $0.id == id }
    }
    
    /// Finds businesses by name (case-insensitive search)
    func searchBusinesses(query: String) -> [Business] {
        let lowerQuery = query.lowercased()
        return businesses.filter { 
            $0.name.lowercased().contains(lowerQuery) || 
            $0.description.lowercased().contains(lowerQuery) ||
            $0.address.lowercased().contains(lowerQuery)
        }
    }
    
    /// Sets the current user
    func setCurrentUser(_ user: User) {
        self.currentUser = user
    }
    
    /// Gets the current user
    func getCurrentUser() -> User? {
        return currentUser
    }
    
    /// Sorts businesses by distance (nearest first)
    func sortByDistance(_ businesses: [Business]) -> [Business] {
        return businesses.sorted { business1, business2 in
            let dist1 = business1.distance ?? Double.infinity
            let dist2 = business2.distance ?? Double.infinity
            return dist1 < dist2
        }
    }
    
    /// Filters businesses within a certain radius (in miles)
    func filterByRadius(_ businesses: [Business], radius: Double) -> [Business] {
        return businesses.filter { business in
            guard let distance = business.distance else { return false }
            return distance <= radius
        }
    }
}

// MARK: - Location Manager

/// Manages user location and zip code handling
class LocationManager {
    private var currentZipCode: String?
    private var currentLatitude: Double?
    private var currentLongitude: Double?
    
    /// Gets user location - either from zip code or attempts to get actual location
    func getLocation() -> (zipCode: String?, latitude: Double?, longitude: Double?) {
        return (currentZipCode, currentLatitude, currentLongitude)
    }
    
    /// Sets location from zip code
    func setLocation(zipCode: String) {
        self.currentZipCode = zipCode
        // In a real implementation, you would geocode the zip code to get lat/long
        // For now, we'll use the zip code for API searches
    }
    
    /// Sets location from coordinates
    func setLocation(latitude: Double, longitude: Double) {
        self.currentLatitude = latitude
        self.currentLongitude = longitude
    }
    
    /// Validates zip code format (US zip codes: 5 digits or 5+4 format)
    static func validateZipCode(_ zipCode: String) -> (isValid: Bool, error: String?) {
        let trimmed = zipCode.trimmingCharacters(in: .whitespaces)
        
        // Syntactical validation: must be numeric
        let digitsOnly = trimmed.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        
        if digitsOnly.isEmpty {
            return (false, "Zip code must contain numbers")
        }
        
        // Semantic validation: US zip codes are 5 digits (or 5+4)
        if digitsOnly.count == 5 {
            return (true, nil)
        } else if digitsOnly.count == 9 {
            return (true, nil)
        } else {
            return (false, "Zip code must be 5 digits (or 9 digits with extension)")
        }
    }
    
    /// Prompts user for zip code input
    static func promptForZipCode() -> String? {
        print("\n📍 LOCATION SETUP")
        print("-" * 60)
        print("To find local businesses, we need your location.")
        print("You can either:")
        print("1. Enter your zip code (recommended)")
        print("2. Enter your city and state (e.g., 'San Francisco, CA')")
        print("\nEnter your zip code or city,state: ", terminator: "")
        
        if let input = readLine()?.trimmingCharacters(in: .whitespaces) {
            if !input.isEmpty {
                // Check if it's a zip code (numeric) or city,state format
                if input.contains(",") {
                    // City, State format
                    return input
                } else {
                    // Try as zip code
                    let validation = validateZipCode(input)
                    if validation.isValid {
                        return input
                    } else {
                        print("⚠️  \(validation.error ?? "Invalid zip code"). Using as city search term.")
                        return input
                    }
                }
            }
        }
        return nil
    }
}

// MARK: - Business API Service

/// Service to fetch real businesses from Foursquare Places API
class BusinessAPIService {
    // Note: In production, store API key securely (e.g., environment variable)
    private let apiKey: String?
    private let baseURL = "https://api.foursquare.com/v3/places/search"
    
    init(apiKey: String? = nil) {
        self.apiKey = apiKey
    }
    
    /// Fetches businesses from Foursquare API based on location and category
    func fetchBusinesses(location: String, category: String? = nil, limit: Int = 20) async throws -> [Business] {
        // If no API key provided, return empty array
        guard let apiKey = apiKey, !apiKey.isEmpty else {
            print("ℹ️  No Foursquare API key provided. Using sample businesses with location data.")
            return []
        }
        
        // Build query parameters
        var queryItems = [URLQueryItem]()
        queryItems.append(URLQueryItem(name: "query", value: category ?? "business"))
        queryItems.append(URLQueryItem(name: "near", value: location))
        queryItems.append(URLQueryItem(name: "limit", value: String(limit)))
        queryItems.append(URLQueryItem(name: "fields", value: "fsq_id,name,location,categories,rating,phone,geocodes"))
        
        var urlComponents = URLComponents(string: baseURL)
        urlComponents?.queryItems = queryItems
        
        guard let url = urlComponents?.url else {
            throw NSError(domain: "BusinessAPIService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
        }
        
        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpMethod = "GET"
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NSError(domain: "BusinessAPIService", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8) ?? "API request failed"
            throw NSError(domain: "BusinessAPIService", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "API request failed: \(errorMessage)"])
        }
        
        let decoder = JSONDecoder()
        let foursquareResponse = try decoder.decode(FoursquareSearchResponse.self, from: data)
        
        return foursquareResponse.results.map { foursquarePlace in
            let category = mapFoursquareCategoryToBusinessCategory(foursquarePlace.categories.first?.name ?? "")
            let address = formatFoursquareAddress(foursquarePlace.location)
            let business = Business(
                name: foursquarePlace.name,
                category: category,
                address: address,
                phone: foursquarePlace.phone,
                description: foursquarePlace.categories.map { $0.name }.joined(separator: ", "),
                isVerified: true,
                latitude: foursquarePlace.geocodes.main?.latitude,
                longitude: foursquarePlace.geocodes.main?.longitude,
                zipCode: foursquarePlace.location.postcode
            )
            
            // Convert Foursquare rating to our rating system (if available)
            if let rating = foursquarePlace.rating {
                // Foursquare ratings are typically 0-10, convert to 1-5 scale
                let normalizedRating = min(5, max(1, Int((rating / 10.0) * 5.0) + 1))
                let review = Review(
                    id: UUID(),
                    userId: "foursquare",
                    rating: normalizedRating,
                    comment: "Foursquare rating: \(String(format: "%.1f", rating))/10",
                    date: Date()
                )
                business.addReview(review)
            }
            
            return business
        }
    }
    
    /// Formats Foursquare location into address string
    private func formatFoursquareAddress(_ location: FoursquareLocation) -> String {
        var addressParts: [String] = []
        
        if let address = location.address {
            addressParts.append(address)
        }
        if let locality = location.locality {
            addressParts.append(locality)
        }
        if let region = location.region {
            addressParts.append(region)
        }
        if let postcode = location.postcode {
            addressParts.append(postcode)
        }
        if let country = location.country {
            addressParts.append(country)
        }
        
        return addressParts.joined(separator: ", ")
    }
    
    /// Maps Foursquare category to our BusinessCategory enum
    private func mapFoursquareCategoryToBusinessCategory(_ categoryName: String) -> BusinessCategory {
        let lowerCategory = categoryName.lowercased()
        
        // Food & Dining
        if lowerCategory.contains("restaurant") || lowerCategory.contains("food") || 
           lowerCategory.contains("cafe") || lowerCategory.contains("bakery") ||
           lowerCategory.contains("bar") || lowerCategory.contains("coffee") {
            return .food
        }
        
        // Retail & Shopping
        if lowerCategory.contains("shop") || lowerCategory.contains("store") ||
           lowerCategory.contains("retail") || lowerCategory.contains("market") ||
           lowerCategory.contains("mall") || lowerCategory.contains("boutique") {
            return .retail
        }
        
        // Services
        if lowerCategory.contains("service") || lowerCategory.contains("salon") ||
           lowerCategory.contains("spa") || lowerCategory.contains("repair") ||
           lowerCategory.contains("cleaning") || lowerCategory.contains("laundry") {
            return .services
        }
        
        // Entertainment
        if lowerCategory.contains("entertainment") || lowerCategory.contains("theater") ||
           lowerCategory.contains("cinema") || lowerCategory.contains("museum") ||
           lowerCategory.contains("art") || lowerCategory.contains("music") ||
           lowerCategory.contains("nightclub") || lowerCategory.contains("venue") {
            return .entertainment
        }
        
        // Health & Wellness
        if lowerCategory.contains("health") || lowerCategory.contains("fitness") ||
           lowerCategory.contains("gym") || lowerCategory.contains("wellness") ||
           lowerCategory.contains("medical") || lowerCategory.contains("clinic") ||
           lowerCategory.contains("pharmacy") || lowerCategory.contains("yoga") {
            return .health
        }
        
        // Default fallback
        return .food
    }
}

// MARK: - Foursquare API Response Models

/// Response structure from Foursquare Places API
struct FoursquareSearchResponse: Codable {
    let results: [FoursquarePlace]
}

struct FoursquarePlace: Codable {
    let fsqId: String
    let name: String
    let location: FoursquareLocation
    let categories: [FoursquareCategory]
    let rating: Double?
    let phone: String?
    let geocodes: FoursquareGeocodes
    
    enum CodingKeys: String, CodingKey {
        case fsqId = "fsq_id"
        case name
        case location
        case categories
        case rating
        case phone
        case geocodes
    }
}

struct FoursquareLocation: Codable {
    let address: String?
    let locality: String?
    let region: String?
    let postcode: String?
    let country: String?
    let formattedAddress: String?
    
    enum CodingKeys: String, CodingKey {
        case address
        case locality
        case region
        case postcode
        case country
        case formattedAddress = "formatted_address"
    }
}

struct FoursquareCategory: Codable {
    let id: Int
    let name: String
}

struct FoursquareGeocodes: Codable {
    let main: FoursquareCoordinates?
}

struct FoursquareCoordinates: Codable {
    let latitude: Double
    let longitude: Double
}

// MARK: - Bot Verification System

/// Implements CAPTCHA-like verification to prevent bot activity
class VerificationSystem {
    /// Generates a simple math verification question
    static func generateVerification() -> (question: String, answer: Int) {
        let num1 = Int.random(in: 1...10)
        let num2 = Int.random(in: 1...10)
        let answer = num1 + num2
        let question = "What is \(num1) + \(num2)?"
        return (question, answer)
    }
    
    /// Verifies user's answer
    static func verify(answer: String, correctAnswer: Int) -> Bool {
        // Syntactical validation: ensure input is numeric
        guard let userAnswer = Int(answer.trimmingCharacters(in: .whitespaces)) else {
            return false
        }
        // Semantic validation: check if answer is correct
        return userAnswer == correctAnswer
    }
}

// MARK: - Interactive Q&A System

/// Intelligent Q&A system to help users find businesses
class QASystem {
    private let manager: BusinessManager
    
    init(manager: BusinessManager) {
        self.manager = manager
    }
    
    /// Processes natural language questions and provides intelligent responses
    func processQuestion(_ question: String) -> String {
        let lowerQuestion = question.lowercased()
        
        // Pattern matching for different question types
        if lowerQuestion.contains("best") || lowerQuestion.contains("top") || lowerQuestion.contains("highest") {
            if lowerQuestion.contains("rating") || lowerQuestion.contains("rated") {
                let sorted = manager.sortByRating(manager.getBusinesses())
                if let top = sorted.first {
                    return "The highest rated business is \(top.name) with an average rating of \(String(format: "%.1f", top.averageRating)) stars (\(top.reviewCount) reviews)."
                }
            } else if lowerQuestion.contains("review") {
                let sorted = manager.sortByReviewCount(manager.getBusinesses())
                if let top = sorted.first {
                    return "\(top.name) has the most reviews (\(top.reviewCount) reviews) with an average rating of \(String(format: "%.1f", top.averageRating)) stars."
                }
            }
        }
        
        if lowerQuestion.contains("category") || lowerQuestion.contains("type") {
            let categories = BusinessCategory.allCases.map { $0.displayName }.joined(separator: ", ")
            return "Available categories are: \(categories). You can filter businesses by these categories."
        }
        
        if lowerQuestion.contains("deal") || lowerQuestion.contains("coupon") || lowerQuestion.contains("discount") {
            let businessesWithDeals = manager.getBusinesses().filter { !$0.deals.isEmpty }
            if businessesWithDeals.isEmpty {
                return "Currently, no businesses have active deals or coupons."
            } else {
                let count = businessesWithDeals.count
                return "There are \(count) business(es) with active deals. Use the 'deals' command to see them all!"
            }
        }
        
        if lowerQuestion.contains("food") || lowerQuestion.contains("restaurant") || lowerQuestion.contains("eat") {
            let foodBusinesses = manager.getBusinesses(category: .food)
            return "There are \(foodBusinesses.count) food and dining businesses available. Use 'list food' to see them."
        }
        
        if lowerQuestion.contains("help") || lowerQuestion.contains("how") {
            return "I can help you find businesses by category, rating, or name. Try asking about 'best rated', 'categories', 'deals', or specific business types like 'food'."
        }
        
        // Default response
        return "I understand you're looking for information. Try asking about 'best rated businesses', 'categories', 'deals', or 'food businesses'. Type 'help' for more options."
    }
}

// MARK: - Report Generator

/// Generates customizable reports for business analysis
class ReportGenerator {
    private let manager: BusinessManager
    
    init(manager: BusinessManager) {
        self.manager = manager
    }
    
    /// Generates a comprehensive business report with customizable options
    func generateReport(
        category: BusinessCategory? = nil,
        sortBy: String = "name",
        includeReviews: Bool = true,
        includeDeals: Bool = true,
        minRating: Double = 0.0
    ) -> String {
        var report = "=" * 60 + "\n"
        report += "LOCAL BUSINESS REPORT\n"
        report += "Generated: \(formatDate(Date()))\n"
        report += "=" * 60 + "\n\n"
        
        var businesses = manager.getBusinesses(category: category)
        
        // Filter by minimum rating
        businesses = businesses.filter { $0.averageRating >= minRating }
        
        // Apply sorting
        switch sortBy.lowercased() {
        case "rating":
            businesses = manager.sortByRating(businesses)
        case "reviews":
            businesses = manager.sortByReviewCount(businesses)
        case "name":
            businesses = manager.sortByName(businesses)
        default:
            businesses = manager.sortByName(businesses)
        }
        
        report += "Total Businesses: \(businesses.count)\n"
        if let category = category {
            report += "Category: \(category.displayName)\n"
        }
        report += "Sort By: \(sortBy.capitalized)\n"
        report += "Minimum Rating: \(String(format: "%.1f", minRating))\n"
        report += "\n" + "-" * 60 + "\n\n"
        
        for (index, business) in businesses.enumerated() {
            report += "\(index + 1). \(business.name)\n"
            report += "   Category: \(business.category.displayName)\n"
            report += "   Address: \(business.address)\n"
            if let phone = business.phone {
                report += "   Phone: \(phone)\n"
            }
            report += "   Rating: \(String(format: "%.1f", business.averageRating)) ⭐ (\(business.reviewCount) reviews)\n"
            report += "   Description: \(business.description)\n"
            
            if includeReviews && !business.reviews.isEmpty {
                report += "\n   Recent Reviews:\n"
                let sortedReviews = business.reviews.sorted()
                for review in sortedReviews.prefix(3) {
                    report += "   - \(review.rating)⭐: \(review.comment)\n"
                }
            }
            
            if includeDeals && !business.deals.isEmpty {
                report += "\n   Active Deals:\n"
                for deal in business.deals.filter({ $0.isValid }) {
                    report += "   - \(deal.title): \(deal.discount)\n"
                }
            }
            
            report += "\n" + "-" * 60 + "\n\n"
        }
        
        // Summary statistics
        if !businesses.isEmpty {
            let avgRating = businesses.map { $0.averageRating }.reduce(0, +) / Double(businesses.count)
            let totalReviews = businesses.reduce(0) { $0 + $1.reviewCount }
            report += "SUMMARY STATISTICS\n"
            report += "-" * 60 + "\n"
            report += "Average Rating Across All: \(String(format: "%.2f", avgRating)) ⭐\n"
            report += "Total Reviews: \(totalReviews)\n"
            report += "Businesses with Deals: \(businesses.filter { !$0.deals.isEmpty }.count)\n"
        }
        
        return report
    }
}

// MARK: - Input Validator

/// Comprehensive input validation system
class InputValidator {
    /// Validates username (syntactical: non-empty, semantic: reasonable length)
    static func validateUsername(_ username: String) -> (isValid: Bool, error: String?) {
        let trimmed = username.trimmingCharacters(in: .whitespaces)
        
        // Syntactical validation
        if trimmed.isEmpty {
            return (false, "Username cannot be empty")
        }
        
        // Semantic validation: reasonable length
        if trimmed.count < 3 {
            return (false, "Username must be at least 3 characters")
        }
        
        if trimmed.count > 20 {
            return (false, "Username must be 20 characters or less")
        }
        
        // Syntactical validation: no special characters that could cause issues
        let allowedCharacters = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_"))
        if trimmed.rangeOfCharacter(from: allowedCharacters.inverted) != nil {
            return (false, "Username can only contain letters, numbers, and underscores")
        }
        
        return (true, nil)
    }
    
    /// Validates rating (syntactical: is integer, semantic: in valid range)
    static func validateRating(_ input: String) -> (isValid: Bool, rating: Int?, error: String?) {
        // Syntactical validation
        guard let rating = Int(input.trimmingCharacters(in: .whitespaces)) else {
            return (false, nil, "Rating must be a number")
        }
        
        // Semantic validation
        if rating < 1 || rating > 5 {
            return (false, nil, "Rating must be between 1 and 5")
        }
        
        return (true, rating, nil)
    }
    
    /// Validates phone number format (basic validation)
    static func validatePhone(_ phone: String) -> (isValid: Bool, error: String?) {
        let trimmed = phone.trimmingCharacters(in: .whitespaces)
        
        // Syntactical validation: contains only digits, spaces, dashes, parentheses
        let phonePattern = "^[\\d\\s\\-\\(\\)]+$"
        let regex = try? NSRegularExpression(pattern: phonePattern)
        let range = NSRange(location: 0, length: trimmed.utf16.count)
        
        guard let regex = regex, regex.firstMatch(in: trimmed, options: [], range: range) != nil else {
            return (false, "Phone number contains invalid characters")
        }
        
        // Semantic validation: reasonable length (7-15 digits)
        let digitsOnly = trimmed.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        if digitsOnly.count < 7 || digitsOnly.count > 15 {
            return (false, "Phone number must contain 7-15 digits")
        }
        
        return (true, nil)
    }
    
    /// Validates that a string is not empty
    static func validateNonEmpty(_ input: String, fieldName: String) -> (isValid: Bool, error: String?) {
        if input.trimmingCharacters(in: .whitespaces).isEmpty {
            return (false, "\(fieldName) cannot be empty")
        }
        return (true, nil)
    }
}

// MARK: - Utility Functions

/// Formats a date for display
func formatDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    formatter.timeStyle = .short
    return formatter.string(from: date)
}

/// String multiplication helper for formatting
extension String {
    static func * (left: String, right: Int) -> String {
        return String(repeating: left, count: right)
    }
}

// MARK: - User Interface

/// Main application interface
class LocalBusinessApp {
    private let manager: BusinessManager
    private let qaSystem: QASystem
    private let reportGenerator: ReportGenerator
    private let locationManager: LocationManager
    private let apiService: BusinessAPIService
    private var userLocation: (zipCode: String?, latitude: Double?, longitude: Double?)
    
    init() {
        self.manager = BusinessManager()
        self.qaSystem = QASystem(manager: manager)
        self.reportGenerator = ReportGenerator(manager: manager)
        self.locationManager = LocationManager()
        // Use Foursquare API key from environment variable or default to provided key
        let apiKey = ProcessInfo.processInfo.environment["FOURSQUARE_API_KEY"] ?? "0RC34VOFJWSSGQIDIJXWYZPBWJFZI0YBFIITH2X2VON0T4KA"
        self.apiService = BusinessAPIService(apiKey: apiKey)
        self.userLocation = (nil, nil, nil)
    }
    
    /// Sets up sample data for demonstration with location information
    private func setupSampleData() {
        // Get user location for distance calculations
        let userLat = userLocation.latitude ?? 37.7749  // Default to San Francisco if not set
        let userLon = userLocation.longitude ?? -122.4194
        
        // Sample businesses with location data
        let cafe = Business(
            name: "The Corner Cafe",
            category: .food,
            address: "123 Main Street, San Francisco, CA 94102",
            phone: "(555) 123-4567",
            description: "Cozy neighborhood cafe serving fresh coffee and pastries",
            isVerified: true,
            latitude: 37.7849,
            longitude: -122.4094,
            zipCode: "94102"
        )
        _ = cafe.calculateDistance(fromLatitude: userLat, longitude: userLon)
        cafe.addReview(Review(id: UUID(), userId: "user1", rating: 5, comment: "Amazing coffee and friendly staff!", date: Date().addingTimeInterval(-86400)))
        cafe.addReview(Review(id: UUID(), userId: "user2", rating: 4, comment: "Great atmosphere, a bit pricey", date: Date().addingTimeInterval(-172800)))
        cafe.addDeal(Deal(id: UUID(), title: "Morning Special", description: "20% off all pastries", discount: "20% off", validUntil: Date().addingTimeInterval(604800), code: "MORNING20"))
        manager.addBusiness(cafe)
        
        let bookstore = Business(
            name: "Pages & Prose Bookstore",
            category: .retail,
            address: "456 Oak Avenue, San Francisco, CA 94103",
            phone: "(555) 234-5678",
            description: "Independent bookstore with curated selection and reading nooks",
            isVerified: true,
            latitude: 37.7749,
            longitude: -122.4194,
            zipCode: "94103"
        )
        _ = bookstore.calculateDistance(fromLatitude: userLat, longitude: userLon)
        bookstore.addReview(Review(id: UUID(), userId: "user3", rating: 5, comment: "Best bookstore in town! Great recommendations.", date: Date().addingTimeInterval(-3600)))
        bookstore.addReview(Review(id: UUID(), userId: "user1", rating: 5, comment: "Love the cozy atmosphere", date: Date().addingTimeInterval(-7200)))
        bookstore.addDeal(Deal(id: UUID(), title: "Student Discount", description: "$5 off any purchase over $20", discount: "$5 off", validUntil: Date().addingTimeInterval(2592000), code: "STUDENT5"))
        manager.addBusiness(bookstore)
        
        let salon = Business(
            name: "Style & Cut Salon",
            category: .services,
            address: "789 Elm Street, San Francisco, CA 94104",
            phone: "(555) 345-6789",
            description: "Full-service salon offering haircuts, styling, and treatments",
            isVerified: true,
            latitude: 37.7649,
            longitude: -122.4294,
            zipCode: "94104"
        )
        _ = salon.calculateDistance(fromLatitude: userLat, longitude: userLon)
        salon.addReview(Review(id: UUID(), userId: "user2", rating: 4, comment: "Good service, professional stylists", date: Date().addingTimeInterval(-43200)))
        manager.addBusiness(salon)
        
        let gym = Business(
            name: "FitLife Gym",
            category: .health,
            address: "321 Pine Road, San Francisco, CA 94105",
            phone: "(555) 456-7890",
            description: "Community gym with modern equipment and group classes",
            isVerified: true,
            latitude: 37.7549,
            longitude: -122.4394,
            zipCode: "94105"
        )
        _ = gym.calculateDistance(fromLatitude: userLat, longitude: userLon)
        gym.addReview(Review(id: UUID(), userId: "user3", rating: 3, comment: "Decent equipment but can get crowded", date: Date().addingTimeInterval(-864000)))
        gym.addDeal(Deal(id: UUID(), title: "New Member Special", description: "First month free", discount: "Free month", validUntil: Date().addingTimeInterval(1209600), code: nil))
        manager.addBusiness(gym)
        
        let restaurant = Business(
            name: "Bella's Italian Kitchen",
            category: .food,
            address: "654 Maple Drive, San Francisco, CA 94106",
            phone: "(555) 567-8901",
            description: "Authentic Italian cuisine in a warm, family-friendly atmosphere",
            isVerified: true,
            latitude: 37.7849,
            longitude: -122.4094,
            zipCode: "94106"
        )
        _ = restaurant.calculateDistance(fromLatitude: userLat, longitude: userLon)
        restaurant.addReview(Review(id: UUID(), userId: "user1", rating: 5, comment: "Best pasta in town! Highly recommend.", date: Date().addingTimeInterval(-36000)))
        restaurant.addReview(Review(id: UUID(), userId: "user2", rating: 5, comment: "Amazing food and service", date: Date().addingTimeInterval(-72000)))
        restaurant.addReview(Review(id: UUID(), userId: "user3", rating: 4, comment: "Great food, long wait times", date: Date().addingTimeInterval(-108000)))
        manager.addBusiness(restaurant)
    }
    
    /// Main application loop
    func run() {
        printWelcome()
        
        // Get user location first (required for finding local businesses)
        if !handleLocationSetup() {
            print("Location setup failed. Exiting...")
            return
        }
        
        // User registration/login with verification
        if !handleUserAuthentication() {
            print("Verification failed. Exiting...")
            return
        }
        
        // Fetch real businesses from API or use sample data
        handleBusinessLoading()
        
        // Main command loop
        var running = true
        while running {
            printMainMenu()
            if let input = readLine()?.trimmingCharacters(in: .whitespaces) {
                running = processCommand(input)
            }
        }
        
        print("\nThank you for supporting local businesses! 👋")
    }
    
    /// Handles location setup - asks for zip code or city
    private func handleLocationSetup() -> Bool {
        if let location = LocationManager.promptForZipCode() {
            locationManager.setLocation(zipCode: location)
            userLocation = locationManager.getLocation()
            print("✅ Location set to: \(location)")
            return true
        }
        return false
    }
    
    /// Loads businesses - either from API or sample data
    private func handleBusinessLoading() {
        print("\n" + "-" * 60)
        print("LOADING BUSINESSES")
        print("-" * 60)
        print("Would you like to:")
        print("1. Fetch real businesses from Foursquare Places API")
        print("2. Use sample businesses with location data")
        print("Enter choice (1 or 2): ", terminator: "")
        
        if let choice = readLine()?.trimmingCharacters(in: .whitespaces) {
            if choice == "1" {
                fetchRealBusinesses()
            } else {
                setupSampleData()
                print("✅ Loaded sample businesses")
            }
        } else {
            setupSampleData()
            print("✅ Loaded sample businesses")
        }
    }
    
    /// Fetches real businesses from Foursquare Places API
    private func fetchRealBusinesses() {
        guard let location = userLocation.zipCode ?? userLocation.latitude.map({ "\($0),\(userLocation.longitude ?? 0)" }) else {
            print("❌ No location available for API search")
            setupSampleData()
            return
        }
        
        print("\nFetching businesses from Foursquare Places API...")
        print("(Using Foursquare API to find real local businesses)")
        
        // Check if API key is available
        let apiKey = ProcessInfo.processInfo.environment["FOURSQUARE_API_KEY"] ?? "0RC34VOFJWSSGQIDIJXWYZPBWJFZI0YBFIITH2X2VON0T4KA"
        if apiKey.isEmpty {
            print("ℹ️  No Foursquare API key found. Using sample businesses with location data.")
            setupSampleData()
            return
        }
        
        // Use async/await for API call with semaphore for synchronous-like behavior
        let semaphore = DispatchSemaphore(value: 0)
        var loadedBusinesses: [Business] = []
        var apiError: Error?
        
        Task {
            do {
                let businesses = try await apiService.fetchBusinesses(location: location, limit: 20)
                loadedBusinesses = businesses
            } catch {
                apiError = error
            }
            semaphore.signal()
        }
        
        // Wait for API call to complete (with timeout)
        let result = semaphore.wait(timeout: .now() + 10)
        
        if result == .timedOut {
            print("⏱️  API request timed out. Using sample data...")
            setupSampleData()
        } else if let error = apiError {
            print("❌ Error fetching businesses: \(error.localizedDescription)")
            print("Using sample data instead...")
            setupSampleData()
        } else if loadedBusinesses.isEmpty {
            print("ℹ️  No businesses found. Using sample data.")
            setupSampleData()
        } else {
            // Calculate distances and add businesses
            for business in loadedBusinesses {
                if let lat = userLocation.latitude, let lon = userLocation.longitude {
                    _ = business.calculateDistance(fromLatitude: lat, longitude: lon)
                }
                manager.addBusiness(business)
            }
            print("✅ Loaded \(loadedBusinesses.count) businesses from Foursquare Places API")
        }
    }
    
    /// Prints welcome message
    private func printWelcome() {
        print("\n" + "=" * 60)
        print("🌟 LOCAL BUSINESS DISCOVERY APP 🌟")
        print("=" * 60)
        print("\nWelcome! This app helps you discover and support")
        print("small, local businesses in your community.")
        print("\nFeatures:")
        print("  • Browse businesses by category")
        print("  • Read and write reviews")
        print("  • Find special deals and coupons")
        print("  • Save your favorite businesses")
        print("  • Interactive Q&A assistance")
        print("  • Customizable business reports")
        print("\n" + "-" * 60 + "\n")
    }
    
    /// Handles user authentication with bot verification
    private func handleUserAuthentication() -> Bool {
        print("Please create a username to get started:")
        print("(Username must be 3-20 characters, letters/numbers/underscores only)")
        
        var username: String?
        while username == nil {
            if let input = readLine()?.trimmingCharacters(in: .whitespaces) {
                let validation = InputValidator.validateUsername(input)
                if validation.isValid {
                    username = input
                } else {
                    print("❌ \(validation.error ?? "Invalid username")")
                    print("Please try again:")
                }
            }
        }
        
        // Bot verification
        print("\n🔒 Bot Verification Required")
        let verification = VerificationSystem.generateVerification()
        print("Please solve: \(verification.question)")
        
        var verified = false
        var attempts = 0
        while !verified && attempts < 3 {
            if let answer = readLine()?.trimmingCharacters(in: .whitespaces) {
                if VerificationSystem.verify(answer: answer, correctAnswer: verification.answer) {
                    verified = true
                    print("✅ Verification successful!")
                } else {
                    attempts += 1
                    if attempts < 3 {
                        print("❌ Incorrect. Please try again:")
                    } else {
                        print("❌ Too many failed attempts.")
                    }
                }
            }
        }
        
        if verified {
            let user = User(username: username!, isVerified: true)
            manager.setCurrentUser(user)
            print("\n✅ Welcome, \(username!)!\n")
            return true
        }
        
        return false
    }
    
    /// Prints main menu
    private func printMainMenu() {
        print("\n" + "-" * 60)
        print("MAIN MENU")
        print("-" * 60)
        print("1. List businesses (all or by category)")
        print("2. Search businesses")
        print("3. View business details")
        print("4. Add a review")
        print("5. View deals/coupons")
        print("6. Manage favorites")
        print("7. Interactive Q&A")
        print("8. Generate custom report")
        print("9. Help")
        print("0. Exit")
        print("-" * 60)
        print("Enter your choice: ", terminator: "")
    }
    
    /// Processes user commands
    private func processCommand(_ input: String) -> Bool {
        let command = input.lowercased()
        
        switch command {
        case "1", "list":
            handleListBusinesses()
        case "2", "search":
            handleSearch()
        case "3", "view", "details":
            handleViewDetails()
        case "4", "review", "add review":
            handleAddReview()
        case "5", "deals", "coupons":
            handleViewDeals()
        case "6", "favorites", "favorite":
            handleFavorites()
        case "7", "qa", "ask", "question":
            handleQ&A()
        case "8", "report", "generate":
            handleGenerateReport()
        case "9", "help":
            printHelp()
        case "0", "exit", "quit":
            return false
        default:
            print("❌ Unknown command. Type 'help' for available commands.")
        }
        
        return true
    }
    
    /// Handles listing businesses
    private func handleListBusinesses() {
        print("\nList businesses:")
        print("1. All businesses")
        print("2. By category")
        print("3. Sorted by rating")
        print("4. Sorted by review count")
        print("5. Sorted by distance (nearest first)")
        print("6. Within radius (miles)")
        print("Enter choice: ", terminator: "")
        
        if let choice = readLine()?.trimmingCharacters(in: .whitespaces) {
            var businesses: [Business] = []
            
            switch choice {
            case "1":
                businesses = manager.getBusinesses()
                businesses = manager.sortByName(businesses)
            case "2":
                print("\nCategories:")
                for (index, category) in BusinessCategory.allCases.enumerated() {
                    print("\(index + 1). \(category.displayName)")
                }
                print("Enter category number: ", terminator: "")
                if let catInput = readLine(), let catIndex = Int(catInput), 
                   catIndex > 0 && catIndex <= BusinessCategory.allCases.count {
                    let category = BusinessCategory.allCases[catIndex - 1]
                    businesses = manager.getBusinesses(category: category)
                    businesses = manager.sortByName(businesses)
                } else {
                    print("❌ Invalid category")
                    return
                }
            case "3":
                businesses = manager.sortByRating(manager.getBusinesses())
            case "4":
                businesses = manager.sortByReviewCount(manager.getBusinesses())
            case "5":
                businesses = manager.getBusinesses()
                // Calculate distances for all businesses
                if let lat = userLocation.latitude, let lon = userLocation.longitude {
                    for business in businesses {
                        _ = business.calculateDistance(fromLatitude: lat, longitude: lon)
                    }
                }
                businesses = manager.sortByDistance(businesses)
            case "6":
                print("Enter radius in miles: ", terminator: "")
                if let radiusInput = readLine(), let radius = Double(radiusInput), radius > 0 {
                    businesses = manager.getBusinesses()
                    // Calculate distances first
                    if let lat = userLocation.latitude, let lon = userLocation.longitude {
                        for business in businesses {
                            _ = business.calculateDistance(fromLatitude: lat, longitude: lon)
                        }
                    }
                    businesses = manager.filterByRadius(businesses, radius: radius)
                    businesses = manager.sortByDistance(businesses)
                    print("\nFound \(businesses.count) business(es) within \(radius) miles")
                } else {
                    print("❌ Invalid radius")
                    return
                }
            default:
                print("❌ Invalid choice")
                return
            }
            
            displayBusinesses(businesses)
        }
    }
    
    /// Displays a list of businesses
    private func displayBusinesses(_ businesses: [Business]) {
        if businesses.isEmpty {
            print("\nNo businesses found.")
            return
        }
        
        print("\n" + "=" * 60)
        print("BUSINESSES (\(businesses.count))")
        print("=" * 60)
        
        for (index, business) in businesses.enumerated() {
            let favorite = manager.getCurrentUser()?.isFavorite(business.id) ?? false
            let favMark = favorite ? " ⭐ FAVORITE" : ""
            print("\n\(index + 1). \(business.name)\(favMark)")
            print("   Category: \(business.category.displayName)")
            print("   Rating: \(String(format: "%.1f", business.averageRating)) ⭐ (\(business.reviewCount) reviews)")
            print("   Address: \(business.address)")
            if let distance = business.distance {
                print("   📍 Distance: \(String(format: "%.1f", distance)) miles away")
            } else if let zipCode = business.zipCode {
                print("   📍 Zip Code: \(zipCode)")
            }
        }
        print("\n" + "=" * 60)
    }
    
    /// Handles business search
    private func handleSearch() {
        print("\nEnter search query: ", terminator: "")
        if let query = readLine()?.trimmingCharacters(in: .whitespaces) {
            let validation = InputValidator.validateNonEmpty(query, fieldName: "Search query")
            guard validation.isValid else {
                print("❌ \(validation.error ?? "Invalid input")")
                return
            }
            
            let results = manager.searchBusinesses(query: query)
            if results.isEmpty {
                print("\nNo businesses found matching '\(query)'")
            } else {
                print("\nFound \(results.count) business(es):")
                displayBusinesses(results)
            }
        }
    }
    
    /// Handles viewing business details
    private func handleViewDetails() {
        print("\nEnter business name or number from list: ", terminator: "")
        if let input = readLine()?.trimmingCharacters(in: .whitespaces) {
            var business: Business?
            
            // Try to find by name
            let allBusinesses = manager.getBusinesses()
            business = allBusinesses.first { $0.name.lowercased() == input.lowercased() }
            
            // If not found, try as index
            if business == nil, let index = Int(input), index > 0 {
                let sorted = manager.sortByName(allBusinesses)
                if index <= sorted.count {
                    business = sorted[index - 1]
                }
            }
            
            if let business = business {
                displayBusinessDetails(business)
            } else {
                print("❌ Business not found")
            }
        }
    }
    
    /// Displays detailed information about a business
    private func displayBusinessDetails(_ business: Business) {
        print("\n" + "=" * 60)
        print(business.name.uppercased())
        print("=" * 60)
        print("Category: \(business.category.displayName)")
        print("Address: \(business.address)")
        if let phone = business.phone {
            print("Phone: \(phone)")
        }
        if let zipCode = business.zipCode {
            print("Zip Code: \(zipCode)")
        }
        // Calculate and display distance if we have user location
        if let userLat = userLocation.latitude, let userLon = userLocation.longitude {
            if let distance = business.calculateDistance(fromLatitude: userLat, longitude: userLon) {
                print("📍 Distance: \(String(format: "%.1f", distance)) miles away")
            }
        } else if let distance = business.distance {
            print("📍 Distance: \(String(format: "%.1f", distance)) miles away")
        }
        print("Rating: \(String(format: "%.1f", business.averageRating)) ⭐ (\(business.reviewCount) reviews)")
        print("Description: \(business.description)")
        
        if !business.reviews.isEmpty {
            print("\n📝 REVIEWS:")
            print("-" * 60)
            let sortedReviews = business.reviews.sorted()
            for review in sortedReviews {
                print("\(review.rating)⭐ - \(review.comment)")
                print("  (by user \(review.userId.prefix(8))...)")
            }
        }
        
        let activeDeals = business.deals.filter { $0.isValid }
        if !activeDeals.isEmpty {
            print("\n💰 ACTIVE DEALS:")
            print("-" * 60)
            for deal in activeDeals {
                print(deal.formattedDescription())
                print()
            }
        }
        
        print("=" * 60)
    }
    
    /// Handles adding a review
    private func handleAddReview() {
        guard let user = manager.getCurrentUser() else {
            print("❌ No user logged in")
            return
        }
        
        print("\nEnter business name: ", terminator: "")
        if let businessName = readLine()?.trimmingCharacters(in: .whitespaces) {
            let validation = InputValidator.validateNonEmpty(businessName, fieldName: "Business name")
            guard validation.isValid else {
                print("❌ \(validation.error ?? "Invalid input")")
                return
            }
            
            let allBusinesses = manager.getBusinesses()
            guard let business = allBusinesses.first(where: { $0.name.lowercased() == businessName.lowercased() }) else {
                print("❌ Business not found")
                return
            }
            
            print("Enter rating (1-5): ", terminator: "")
            if let ratingInput = readLine() {
                let validation = InputValidator.validateRating(ratingInput)
                guard validation.isValid, let rating = validation.rating else {
                    print("❌ \(validation.error ?? "Invalid rating")")
                    return
                }
                
                print("Enter your review comment: ", terminator: "")
                if let comment = readLine()?.trimmingCharacters(in: .whitespaces) {
                    let commentValidation = InputValidator.validateNonEmpty(comment, fieldName: "Review comment")
                    guard commentValidation.isValid else {
                        print("❌ \(commentValidation.error ?? "Invalid input")")
                        return
                    }
                    
                    let review = Review(id: UUID(), userId: user.id, rating: rating, comment: comment, date: Date())
                    if business.addReview(review) {
                        print("✅ Review added successfully!")
                    } else {
                        print("❌ Failed to add review")
                    }
                }
            }
        }
    }
    
    /// Handles viewing deals
    private func handleViewDeals() {
        let allBusinesses = manager.getBusinesses()
        let businessesWithDeals = allBusinesses.filter { !$0.deals.filter { $0.isValid }.isEmpty }
        
        if businessesWithDeals.isEmpty {
            print("\nNo active deals available at this time.")
            return
        }
        
        print("\n" + "=" * 60)
        print("ACTIVE DEALS & COUPONS")
        print("=" * 60)
        
        for business in businessesWithDeals {
            print("\n🏪 \(business.name)")
            print("   \(business.address)")
            print("   Category: \(business.category.displayName)")
            print("\n   Deals:")
            for deal in business.deals.filter({ $0.isValid }) {
                print("   " + deal.formattedDescription().replacingOccurrences(of: "\n", with: "\n   "))
                print()
            }
            print("-" * 60)
        }
    }
    
    /// Handles favorites management
    private func handleFavorites() {
        guard let user = manager.getCurrentUser() else {
            print("❌ No user logged in")
            return
        }
        
        print("\nFavorites Menu:")
        print("1. View my favorites")
        print("2. Add to favorites")
        print("3. Remove from favorites")
        print("Enter choice: ", terminator: "")
        
        if let choice = readLine()?.trimmingCharacters(in: .whitespaces) {
            switch choice {
            case "1":
                let favoriteIds = user.favoriteBusinesses
                if favoriteIds.isEmpty {
                    print("\nYou have no favorite businesses yet.")
                } else {
                    let favorites = favoriteIds.compactMap { manager.findBusiness(byId: $0) }
                    print("\n⭐ YOUR FAVORITE BUSINESSES:")
                    displayBusinesses(favorites)
                }
            case "2":
                print("\nEnter business name: ", terminator: "")
                if let name = readLine()?.trimmingCharacters(in: .whitespaces) {
                    let allBusinesses = manager.getBusinesses()
                    if let business = allBusinesses.first(where: { $0.name.lowercased() == name.lowercased() }) {
                        if user.addFavorite(business.id) {
                            print("✅ Added \(business.name) to favorites!")
                        } else {
                            print("ℹ️ \(business.name) is already in your favorites")
                        }
                    } else {
                        print("❌ Business not found")
                    }
                }
            case "3":
                print("\nEnter business name: ", terminator: "")
                if let name = readLine()?.trimmingCharacters(in: .whitespaces) {
                    let allBusinesses = manager.getBusinesses()
                    if let business = allBusinesses.first(where: { $0.name.lowercased() == name.lowercased() }) {
                        if user.removeFavorite(business.id) {
                            print("✅ Removed \(business.name) from favorites")
                        } else {
                            print("ℹ️ \(business.name) is not in your favorites")
                        }
                    } else {
                        print("❌ Business not found")
                    }
                }
            default:
                print("❌ Invalid choice")
            }
        }
    }
    
    /// Handles interactive Q&A
    private func handleQ&A() {
        print("\n" + "=" * 60)
        print("INTERACTIVE Q&A ASSISTANT")
        print("=" * 60)
        print("Ask me anything about businesses!")
        print("Examples:")
        print("  • 'What are the best rated businesses?'")
        print("  • 'What categories are available?'")
        print("  • 'Are there any deals available?'")
        print("  • 'Tell me about food businesses'")
        print("\nType 'back' to return to main menu")
        print("-" * 60)
        
        var active = true
        while active {
            print("\n💬 Your question: ", terminator: "")
            if let question = readLine()?.trimmingCharacters(in: .whitespaces) {
                if question.lowercased() == "back" {
                    active = false
                } else {
                    let validation = InputValidator.validateNonEmpty(question, fieldName: "Question")
                    if validation.isValid {
                        let response = qaSystem.processQuestion(question)
                        print("\n🤖 Assistant: \(response)")
                    } else {
                        print("❌ Please enter a valid question")
                    }
                }
            }
        }
    }
    
    /// Handles report generation
    private func handleGenerateReport() {
        print("\n" + "=" * 60)
        print("CUSTOM REPORT GENERATOR")
        print("=" * 60)
        
        var category: BusinessCategory? = nil
        var sortBy = "name"
        var includeReviews = true
        var includeDeals = true
        var minRating = 0.0
        
        // Category selection
        print("\nFilter by category? (Enter number, or 0 for all)")
        for (index, cat) in BusinessCategory.allCases.enumerated() {
            print("\(index + 1). \(cat.displayName)")
        }
        print("0. All categories")
        print("Choice: ", terminator: "")
        if let catInput = readLine(), let catIndex = Int(catInput), 
           catIndex > 0 && catIndex <= BusinessCategory.allCases.count {
            category = BusinessCategory.allCases[catIndex - 1]
        }
        
        // Sort option
        print("\nSort by:")
        print("1. Name (alphabetical)")
        print("2. Rating (highest first)")
        print("3. Review count (most reviewed first)")
        print("Choice: ", terminator: "")
        if let sortInput = readLine() {
            switch sortInput {
            case "2": sortBy = "rating"
            case "3": sortBy = "reviews"
            default: sortBy = "name"
            }
        }
        
        // Include reviews
        print("\nInclude reviews in report? (y/n): ", terminator: "")
        if let reviewsInput = readLine()?.lowercased() {
            includeReviews = reviewsInput == "y" || reviewsInput == "yes"
        }
        
        // Include deals
        print("Include deals in report? (y/n): ", terminator: "")
        if let dealsInput = readLine()?.lowercased() {
            includeDeals = dealsInput == "y" || dealsInput == "yes"
        }
        
        // Minimum rating filter
        print("Minimum rating filter (0.0 - 5.0, or press Enter for 0.0): ", terminator: "")
        if let ratingInput = readLine()?.trimmingCharacters(in: .whitespaces), !ratingInput.isEmpty {
            if let rating = Double(ratingInput), rating >= 0.0 && rating <= 5.0 {
                minRating = rating
            }
        }
        
        // Generate and display report
        let report = reportGenerator.generateReport(
            category: category,
            sortBy: sortBy,
            includeReviews: includeReviews,
            includeDeals: includeDeals,
            minRating: minRating
        )
        
        print("\n" + report)
        
        // Option to save report
        print("\nSave report to file? (y/n): ", terminator: "")
        if let saveInput = readLine()?.lowercased(), saveInput == "y" || saveInput == "yes" {
            let filename = "business_report_\(Int(Date().timeIntervalSince1970)).txt"
            do {
                try report.write(toFile: filename, atomically: true, encoding: .utf8)
                print("✅ Report saved to \(filename)")
            } catch {
                print("❌ Failed to save report: \(error.localizedDescription)")
            }
        }
    }
    
    /// Prints help information
    private func printHelp() {
        print("\n" + "=" * 60)
        print("HELP & INSTRUCTIONS")
        print("=" * 60)
        print("""
        
        COMMANDS:
        • List businesses: Browse all businesses or filter by category
        • Search: Find businesses by name, description, or address
        • View details: See full information about a specific business
        • Add review: Leave a rating and comment for a business
        • View deals: See all active coupons and special offers
        • Manage favorites: Save and organize your favorite businesses
        • Interactive Q&A: Ask questions about businesses (intelligent assistant)
        • Generate report: Create customizable business analysis reports
        • Help: Show this help message
        
        FEATURES:
        • All businesses are organized by category (Food, Retail, Services, etc.)
        • Reviews are rated 1-5 stars and can be sorted
        • Deals include discount codes and expiration dates
        • Favorites are saved per user session
        • Reports can be customized by category, sorting, and filters
        • Input validation ensures data quality
        
        ACCESSIBILITY:
        • Clear menu structure with numbered options
        • Descriptive error messages
        • Consistent formatting for easy reading
        • Keyboard-friendly navigation
        
        TIPS:
        • Use the Q&A feature to quickly find information
        • Generate reports to analyze business data
        • Save your favorite businesses for quick access
        • Check deals regularly for special offers
        
        """ + "=" * 60)
    }
}

// MARK: - Application Entry Point

/// Main entry point for the application
let app = LocalBusinessApp()
app.run()


