# BloodSync - Emergency Blood Donation App Architecture

## Overview
An emergency blood donation app connecting donors with hospitals, featuring real-time blood inventory management, emergency ZAP alerts, and location-based hospital search.

## Core Features
1. **Authentication System**
    - Login page with Hospital Staff toggle
    - Role-based access (Donor vs Hospital Staff)
    - Persistent session management

2. **Donor Features**
    - Blood donation at nearest hospital
    - Donation history tracking
    - Emergency ZAP notifications
    - Hospital finder with blood inventory

3. **Hospital Staff Features**
    - All donor features +
    - Blood inventory management for their hospital
    - Update available blood units by group

4. **ZAP Emergency System**
    - Emergency button for blood requests
    - Blood group selection
    - Location-based alert to all users
    - Display nearest hospitals with required blood

5. **Hospital Search & Discovery**
    - City-based hospital search
    - Distance calculation from user location
    - Blood group statistics per hospital
    - Filter by required blood group

## Technical Architecture

### Data Models (lib/models/)
1. **User Model**
    - id, email, name, phone
    - isHospitalStaff (boolean)
    - hospitalId (if staff member)
    - bloodGroup
    - location coordinates
    - created_at, updated_at

2. **Hospital Model**
    - id, name, address, city
    - location (latitude, longitude)
    - phone, email
    - bloodInventory (Map<BloodGroup, int>)
    - created_at, updated_at

3. **Donation Model**
    - id, donorId, donorName
    - hospitalId, hospitalName
    - bloodGroup, units
    - donationDate, status
    - created_at, updated_at

4. **EmergencyRequest Model**
    - id, requesterId, requesterName
    - bloodGroup, location
    - timestamp, status
    - nearestHospitals (list of hospitals with required blood)

### Services (lib/services/)
1. **AuthService** - User authentication and session management
2. **UserService** - User CRUD operations
3. **HospitalService** - Hospital data management
4. **DonationService** - Donation history tracking
5. **EmergencyService** - ZAP alert management
6. **LocationService** - GPS location and distance calculations
7. **NotificationService** - In-app notifications for emergency alerts
8. **StorageService** - Local storage using shared_preferences

### UI Screens (lib/screens/)
1. **LoginScreen** - Email/password login with staff toggle
2. **DonorHomeScreen** - Dashboard with donation stats, ZAP button
3. **HospitalStaffHomeScreen** - Dashboard with inventory management
4. **DonationHistoryScreen** - List of past donations
5. **DonateBLoodScreen** - Form to record new donation
6. **EmergencyZapScreen** - Emergency blood request interface
7. **HospitalListScreen** - City-based hospital search with filters
8. **HospitalDetailScreen** - Individual hospital info and blood inventory
9. **InventoryManagementScreen** - Hospital staff blood inventory editor
10. **EmergencyAlertsScreen** - View active emergency requests

### UI Design Approach
- **Vibrant & Energetic** style with emergency/medical theme
- Primary: Deep red (#C62828) - emergency/blood theme
- Secondary: Teal/cyan (#00897B) - medical/hospital theme
- Accent: Amber (#FFA000) - urgent alerts
- Light mode: Clean white backgrounds with vibrant accents
- Dark mode: Dark grays with bright, visible accents
- Generous spacing, modern sans-serif fonts
- Card-based layouts with rounded corners
- Prominent ZAP button with pulse animation
- Blood group badges with color coding

## Implementation Status: ✅ COMPLETED

All features have been successfully implemented:

### ✅ Data Layer
- User, Hospital, Donation, and EmergencyRequest models with full JSON serialization
- StorageService for local persistence using shared_preferences
- Sample data initialization with 8 hospitals across 4 cities, 5 users, and 4 donation records

### ✅ Services
- AuthService: Login/logout with session management
- UserService: User CRUD operations
- HospitalService: Hospital management and blood inventory updates
- DonationService: Donation tracking and statistics
- EmergencyService: Emergency request creation and hospital matching
- LocationService: GPS location and distance calculations using geolocator

### ✅ State Management
- AuthProvider: Authentication state and user session
- EmergencyProvider: Emergency alerts and active requests

### ✅ UI Screens
1. LoginScreen: Email/password login with hospital staff toggle
2. DonorHomeScreen: Dashboard with donation stats and animated ZAP button
3. HospitalStaffHomeScreen: Staff dashboard with blood inventory grid and management
4. EmergencyZapScreen: Emergency request with blood group selection
5. EmergencyResultScreen: Display nearest hospitals with required blood
6. HospitalListScreen: Search hospitals by city and blood group with distance
7. HospitalDetailScreen: Full hospital information and blood inventory
8. DonationHistoryScreen: User's past donations
9. DonateBloodScreen: Record new donation at selected hospital
10. InventoryManagementScreen: Hospital staff blood inventory editor
11. EmergencyAlertsScreen: View all active emergency requests

### ✅ Navigation & Integration
- Full GoRouter implementation with authentication guards
- Dynamic routing based on user role (donor vs hospital staff)
- Platform permissions configured for Android and iOS location services

### ✅ Design
- Vibrant & Energetic theme with blood donation color palette (red, teal, amber)
- Animated pulse effect on ZAP button
- Modern card-based layouts with generous spacing
- Blood group color coding throughout the app
- Gradient headers and smooth transitions

## Demo Accounts
- **Donor**: john.doe@email.com (password: any)
- **Hospital Staff**: dr.smith@citygeneral.com (password: any)

## Technical Stack
- **State Management**: Provider
- **Navigation**: GoRouter with authentication routing
- **Local Storage**: shared_preferences
- **Location**: geolocator with permission handling
- **UI**: Material 3 with custom theme
