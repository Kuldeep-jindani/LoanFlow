# LoanFlow CRM - Architecture Document

## App Overview
A comprehensive offline CRM app for loan sales professionals in India to manage leads, track loan applications, and streamline the entire loan lifecycle from lead generation to completion.

## Core Features

### 1. Lead Management
- Create and manage leads with applicant and co-applicant information
- OCR/Camera text scanning for Aadhar, PAN card details
- Track lead status through pipeline stages
- Store customer documents and personal information

### 2. Loan Types
- Mortgage Loan
- Self Construction Loan
- Home Loan

### 3. Customer Types
- Salaried employees
- Self-employed individuals (with ITR credentials)

### 4. Process Stages
- **Leads**: Initial prospect stage
- **Logged In**: Application submitted
  - Valuation Pending
  - Valuation Done (with land/construction values)
- **Completed**: Loan disbursed
- **Stage Update**: Track progress updates

### 5. Additional Features
- Text message templates (create, edit, delete, share)
- Daily status tracking dashboard
- Offline-first data storage
- OCR text scanning capability

## Data Models

### User Model
- id, name, email, phone
- created_at, updated_at

### Lead Model
- id, created_by_user_id
- loan_type (mortgage/self_construction/home)
- customer_type (salaried/self_employed)
- stage (leads/logged_in/completed/stage_update)
- valuation_status (pending/done) - only for logged_in stage
- land_value_per_sqft, construction_value (if valuation done)
- created_at, updated_at

### Applicant Model
- id, lead_id
- is_primary (true for main applicant, false for co-applicants)
- full_name, father_name, mother_name, spouse_name
- aadhar_number, pan_number
- mobile_number
- property_address, current_address
- itr_username, itr_password (for self-employed only)
- created_at, updated_at

### MessageTemplate Model
- id, title, content
- created_at, updated_at

## UI/UX Design Approach

**Design Style**: Sophisticated Monochrome with Brand Accent
- Clean, professional interface suitable for financial services
- Primary accent: Deep teal (#0EA5E9) for trust and professionalism
- Secondary accent: Amber (#F59E0B) for important actions
- Success green (#10B981) for completed stages

**Color Palette**:
Light Mode:
- Background: Pure white (#FFFFFF)
- Cards: Soft blue-grey (#F8FAFC)
- Borders: Light blue-grey (#E8EDF2)
- Text: Dark charcoal (#1C1C1C)

Dark Mode:
- Background: Deep blue-charcoal (#0F1419)
- Cards: Blue-grey elevation (#1E2430)
- Borders: Medium blue-grey (#2A3340)
- Text: Light grey (#E0E0E0)

## Screen Structure

### 1. Home Dashboard
- Overview cards: Total leads, logged in, completed
- Quick action buttons
- Recent leads list
- Bottom navigation: Home, Leads, Templates, Settings

### 2. Leads List Screen
- Filter by stage (all, leads, logged in, completed)
- Search functionality
- Lead cards showing key info
- FAB to create new lead

### 3. Create/Edit Lead Screen
- Multi-step form
  - Step 1: Loan & customer type selection
  - Step 2: Primary applicant details with OCR scan
  - Step 3: Co-applicants (add multiple)
  - Step 4: Stage & valuation details
- OCR button for scanning Aadhar/PAN

### 4. Lead Detail Screen
- Full lead information display
- Edit capability
- Stage update options
- Share lead summary

### 5. Templates Screen
- List of message templates
- Create/Edit/Delete templates
- Share template content

### 6. Settings Screen
- User profile
- App preferences
- Data management

## Service Layer

### LocalStorageService
- Manages shared_preferences for data persistence
- Key-value storage for all models

### LeadService
- CRUD operations for leads
- Filter by stage, search
- Sample data initialization

### ApplicantService
- CRUD operations for applicants
- Link to parent lead
- Sample data initialization

### TemplateService
- CRUD operations for message templates
- Sample data initialization

### OCRService
- Camera integration
- Text recognition from images
- Parse Aadhar/PAN formats

## Technical Implementation Steps

1. ✅ Architecture planning
2. ✅ Update theme with sophisticated monochrome design
3. ✅ Create all data models with toJson/fromJson/copyWith
4. ✅ Implement service classes with local storage
5. ✅ Build reusable UI components (cards, buttons, forms)
6. ✅ Implement Home Dashboard
7. ✅ Implement Leads List & Detail screens
8. ✅ Implement Create/Edit Lead with multi-step form
9. ✅ Integrate OCR functionality
10. ✅ Implement Templates screen
11. ✅ Implement Settings screen
12. ✅ Add navigation and routing
13. ✅ Test and debug with compile_project

## Implementation Complete

All features have been successfully implemented with a clean, modern UI following sophisticated monochrome design principles.

## Dependencies Required
- shared_preferences: Local storage
- google_mlkit_text_recognition: OCR functionality
- camera: Camera access for OCR
- share_plus: Share templates
- intl: Date formatting
- permission_handler: Camera permissions
