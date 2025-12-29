# Location-Based Features Guide

## Overview

The Local Business Discovery App now includes comprehensive location-based functionality to help users find actual local businesses in their area.

## Key Features

### 1. Location Input

The app requests your location at startup in one of two ways:

- **Zip Code**: Enter a 5-digit US zip code (e.g., "94102")
- **City, State**: Enter city and state (e.g., "San Francisco, CA")

Both formats are validated and accepted.

### 2. Real Business Data

The app can fetch real businesses from the Yelp Fusion API:

- **With API Key**: Fetches actual businesses from Yelp based on your location
- **Without API Key**: Uses sample businesses with realistic location data

To use real businesses:
```bash
export YELP_API_KEY='your-api-key-here'
swift main.swift
```

Get a free API key at: https://www.yelp.com/developers

### 3. Distance Calculation

All businesses display their distance from your location:

- Uses the Haversine formula for accurate distance calculation
- Distance shown in miles
- Automatically calculated when you view businesses

### 4. Distance-Based Sorting

Sort businesses by proximity:

- **Option 5** in the list menu: "Sorted by distance (nearest first)"
- Shows closest businesses first
- Helps you find businesses near you

### 5. Radius Filtering

Find businesses within a specific distance:

- **Option 6** in the list menu: "Within radius (miles)"
- Enter a radius (e.g., "5" for 5 miles)
- Shows only businesses within that distance
- Automatically sorted by distance

## Usage Examples

### Example 1: Finding Nearby Restaurants

1. Start the app and enter your zip code: `94102`
2. Choose to use sample data or fetch from Yelp
3. Select "List businesses" (option 1)
4. Choose "Sorted by distance" (option 5)
5. View restaurants nearest to you

### Example 2: Finding Businesses Within 3 Miles

1. Select "List businesses" (option 1)
2. Choose "Within radius" (option 6)
3. Enter radius: `3`
4. View all businesses within 3 miles, sorted by distance

### Example 3: Using Real Yelp Data

1. Set your Yelp API key:
   ```bash
   export YELP_API_KEY='your-key-here'
   ```

2. Run the app:
   ```bash
   swift main.swift
   ```

3. Enter your location (zip code or city, state)

4. Choose option 1 to fetch from Yelp API

5. Browse real businesses in your area with:
   - Actual business names and addresses
   - Real ratings from Yelp
   - Accurate location data
   - Distance calculations

## Technical Details

### Distance Calculation

The app uses the Haversine formula to calculate distances:

```
a = sin²(Δφ/2) + cos φ1 ⋅ cos φ2 ⋅ sin²(Δλ/2)
c = 2 ⋅ atan2( √a, √(1−a) )
d = R ⋅ c
```

Where:
- φ is latitude
- λ is longitude
- R is Earth's radius (≈ 3,959 miles)
- d is the distance

### Location Storage

Each business stores:
- `latitude`: Decimal degrees (e.g., 37.7749)
- `longitude`: Decimal degrees (e.g., -122.4194)
- `zipCode`: String (e.g., "94102")
- `distance`: Computed distance from user (miles)

### API Integration

The app integrates with Yelp Fusion API v3:

- Endpoint: `https://api.yelp.com/v3/businesses/search`
- Authentication: Bearer token (API key)
- Parameters: location, categories, limit
- Response: JSON with business data

## Benefits

1. **Real Local Businesses**: Find actual businesses in your area
2. **Distance Awareness**: Know how far businesses are from you
3. **Convenience**: Sort by distance to find nearest options
4. **Flexibility**: Works with or without API key
5. **Accuracy**: Uses proven distance calculation formulas

## Tips

- Enter your zip code for most accurate results
- Use radius filtering to find businesses within walking/driving distance
- Sort by distance when you want the closest options
- Set up a Yelp API key for real business data (free tier available)
- Sample data includes location info for testing without API

## Troubleshooting

**No distance shown?**
- Make sure you entered your location at startup
- Check that businesses have location data (latitude/longitude)

**API not working?**
- Verify your API key is set: `echo $YELP_API_KEY`
- Check that your API key is valid
- The app will fall back to sample data if API fails

**Distance seems wrong?**
- Ensure you entered the correct zip code
- Location data must be accurate for distance calculations

## Future Enhancements

Potential improvements:
- Automatic GPS location detection
- Map visualization of businesses
- Directions to businesses
- Multiple location support
- Location history

