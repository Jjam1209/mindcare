# MCI Risk Assessment Mobile Application - Development Journey Summary

## Project Overview

The MCI (Mild Cognitive Impairment) Risk Assessment Application is a comprehensive cross-platform mobile health application developed using Flutter framework, designed to assess cognitive impairment risk in elderly populations, particularly targeting Malaysian communities. This application serves as a digital tool for healthcare professionals and researchers to collect, analyze, and predict MCI risk through a combination of validated clinical assessments, lifestyle questionnaires, dietary evaluations, and machine learning predictions.

---

## Technical Architecture and Technology Stack

### Core Technologies
- **Framework**: Flutter (Dart) - enabling cross-platform deployment on Android, iOS, Windows, macOS, and Linux
- **Backend Services**: Firebase (Cloud Firestore, Authentication, Analytics)
- **Local Database**: Drift (SQLite) with sqflite_common_ffi for desktop platform support
- **State Management**: StatefulWidget with setState, SharedPreferences for persistent settings
- **Architecture Pattern**: Service-oriented architecture with separation of concerns

### Project Structure
The application comprises **43 Dart files** organized into a clean architecture:
- **Pages (25+ screens)**: User interface components for each assessment module
- **Services (6 services)**: Business logic including prediction algorithms, database operations, and Firebase synchronization
- **Data Layer**: Local SQLite database with Drift ORM, Firebase Cloud Firestore integration
- **Utilities**: Localization system (1600+ lines), test state management, and helper functions

---

## Key Features and Modules

### 1. Multi-Language Support (Bilingual - English/Malay)
Implemented a comprehensive localization system with over 1,600 lines of translation strings supporting:
- Dynamic language switching without app restart
- Bilingual food item names with proper formatting (italics for English scientific names, normal for Malay local names)
- Contextual translations for medical terminology, questionnaire options, and user interface elements
- Automatic language detection and persistence using SharedPreferences

### 2. User Authentication and Data Management
- IC Number-based user identification system
- Secure data collection and storage
- Terms and conditions acceptance flow
- User profile management with comprehensive demographic data

### 3. Demographic Data Collection
Comprehensive demographic questionnaire capturing:
- Personal information (name, IC number, age, gender, phone number)
- Geographic data (state, district selection with dynamic dropdowns)
- Socioeconomic indicators (education level, years of education, household income, working status)
- Race and marital status
- Form validation with mandatory field enforcement

### 4. Clinical Assessment Modules

#### GDS (Geriatric Depression Scale) - 15 Items
- Standardized depression screening tool
- Yes/No response format with reverse scoring
- Animated question transitions with slide, fade, and scale effects
- Score interpretation: 0-4 (Normal), 5-9 (Mild Depression), 10-15 (Severe Depression)

#### IADL (Instrumental Activities of Daily Living) - 8 Items
- Functional independence assessment
- Multiple choice responses with weighted scoring
- Activities: telephone use, shopping, food preparation, housekeeping, laundry, transportation, medication management, financial management
- Gender-specific scoring considerations

#### ADL (Activities of Daily Living) - 6 Items
- Basic self-care ability assessment
- Evaluates: bathing, dressing, toileting, transferring, continence, feeding
- Independence scoring with detailed response options

### 5. MY-MINDD Dietary Assessment (Mediterranean-MIND Diet)
A comprehensive dietary assessment tool featuring **11 food categories** with **70+ food items**:

#### Brain-Healthy Food Categories (Higher Score = Better):
1. **Whole Grains**: Brown rice, chapati, cornflakes, oat, wholemeal bread, etc.
2. **Green Leafy Vegetables**: Spinach, kangkung, kailan, lettuce, ulam raja, pegaga, etc.
3. **Other Vegetables**: Cabbage, carrots, broccoli, cucumber, tomatoes, etc.
4. **Flavonoid-Rich Fruits**: Berries, grapes, apples, oranges, bananas, tropical fruits
5. **Deep Sea Fish**: Salmon, mackerel, sardines, tuna, anchovies
6. **Legumes & Soy**: Tofu, tempeh, chickpeas, lentils, nuts (almonds, walnuts)
7. **Poultry**: Chicken, duck (various cooking methods)

#### Foods to Limit (Higher Consumption = Lower Score):
8. **Desserts & Sweets**: Traditional kuih, cakes, ice cream, sweetened beverages
9. **Butter & Margarine**: Cooking fats and spreads
10. **Red Meat**: Beef, mutton, processed meats
11. **Fried Foods**: Keropok, pisang goreng, spring rolls, fast food items

#### Dietary Assessment Features:
- Visual serving size guides with custom icons for each food category
- Frequency consumption tracking (per day/week/month/never)
- Serving quantity input with unit-specific measurements
- Local Malaysian food items with culturally appropriate examples
- Automatic score calculation based on consumption patterns

### 6. Anthropometric Measurements
- Height (cm) and Weight (kg) input
- Automatic BMI calculation
- Visual BMI indicator gauge
- Malaysian BMI Range Guide:
  - Underweight: < 22
  - Normal: 22 - 27
  - Overweight: > 27
- Color-coded feedback (amber, green, red)

### 7. Lifestyle Assessment
- **Smoking Status**: Current smoker, ex-smoker, non-smoker
- **Alcohol Consumption**: Yes/No with frequency details
- **Physical Activity Questionnaire**: Detailed activity assessment with MET scoring
- **Social Activity Questionnaire**: Social engagement frequency and types

### 8. Medical History
- Hypertension status
- Hyperlipidemia (high cholesterol) status
- Diabetes status
- Yes/No responses with data validation

---

## Machine Learning Prediction System

### MCI Risk Prediction Algorithm
Implemented a sophisticated **Gradient Boosting-based prediction model** derived from research data:

#### Model Specifications:
- **Algorithm**: Weighted Feature Importance scoring with Logistic Transformation
- **Performance Metrics**: AUC Score: 0.9714, Accuracy: 91.97%
- **Training Method**: SMOTETomek class balancing
- **Features**: 14 key predictive features with empirically derived weights

#### Feature Engineering:
1. **Lifestyle Score**: Combined smoking + alcohol + social + physical activity
2. **Income Level**: Categorized household income
3. **Age Group**: Age stratification
4. **BMI Category**: Underweight/Normal/Overweight classification
5. **Combined Risk Score**: Aggregate health risk indicator
6. **Activity Scores**: Normalized social and physical activity metrics

#### Top Predictive Features (by importance):
1. Combined Risk Score (0.1762)
2. GDS Score (0.1150)
3. IADL Score (0.1101)
4. Education Years (0.0842)
5. Age (0.0781)
6. Diet Score (0.0717)
7. BMI (0.0693)
8. And 7 additional features...

### Risk Classification:
- **Low Risk**: < 35% probability (Green indicator)
- **Moderate Risk**: 35-65% probability (Orange indicator)
- **High Risk**: > 65% probability (Red indicator)

### Confidence Levels:
- High confidence for probabilities < 25% or > 75%
- Medium confidence for 25-35% or 65-75%
- Low confidence for 35-65% range

---

## Personalized Health Tips System

The application generates **11 personalized health recommendations** based on user data:

1. **Smoking Cessation/Maintenance**
2. **Alcohol Consumption Guidance**
3. **Social Activity Improvement/Maintenance**
4. **Physical Activity Recommendations**
5. **Blood Pressure Management**
6. **Cholesterol Management**
7. **Diabetes Management**
8. **BMI/Weight Management**
9. **Depression Score Guidance**
10. **Functional Independence Tips**
11. **Dietary Improvement Suggestions**

Each tip is color-coded:
- **Green (Maintain)**: User is doing well in this area
- **Red (Improve)**: Area needs attention and improvement

---

## Data Management and Synchronization

### Local Database (Drift/SQLite)
**8 Database Tables**:
1. **Users**: IC number, gender, age, creation timestamp
2. **Assessments**: Test results for GDS, IADL, ADL, MYMINDD
3. **MyMinddBreakdown**: Detailed dietary category scores
4. **DemographicData**: Complete demographic information
5. **LifestyleData**: Smoking, alcohol, activity data
6. **HistoryData**: Medical history records
7. **AntropometriData**: Height, weight, BMI measurements
8. **MCIPredictions**: Prediction results and confidence levels

### Firebase Cloud Synchronization
- Real-time data synchronization to Cloud Firestore
- Offline-first architecture with sync flags
- Session-based data grouping for multi-session tracking
- Automatic retry mechanism for failed syncs

### Data Flow:
1. User inputs data through UI forms
2. Data validated and saved to local SQLite database
3. Background service syncs to Firebase Cloud Firestore
4. Sync status tracked per record for reliability

---

## User Interface and Experience

### Design Principles:
- **Material Design 3**: Modern, accessible UI components
- **Responsive Layout**: Adapts to different screen sizes
- **Accessibility**: Large touch targets, clear typography, high contrast
- **Progress Indicators**: Visual feedback during assessments
- **Animated Transitions**: Smooth slide, fade, and scale animations for question navigation

### Key UI Components:
- **Visual BMI Gauge**: Semi-circular indicator with color gradients
- **Progress Bars**: Assessment completion tracking
- **Food Serving Guides**: Visual portion size references
- **Risk Indicator Wheel**: Animated percentage gauge for MCI risk
- **History Cards**: Assessment history with expandable details
- **Profile Dashboard**: Comprehensive user data overview

### Navigation Flow:
```
Splash → Language Selection → Terms & Conditions → Landing/Login
    ↓
Home Dashboard
    ├── Start Assessment → Demographic → Lifestyle → History → Anthropometry
    │                           ↓
    │                   Test Navigation → GDS → IADL → ADL → MY-MINDD
    │                           ↓
    │                   Prediction Results → Health Tips
    │
    ├── View History → Assessment Details
    ├── Profile → User Information
    └── Settings → Language Toggle
```

---

## Testing and Quality Assurance

### Field Testing Locations:
- PAWE Labu
- HCare UKM KL
- PAWE Beranang
- PAWE Rembau
- Institut Jantung Negara (IJN)

### Testing Activities:
- User Acceptance Testing (UAT) with elderly participants
- Bilingual interface validation
- Data collection workflow optimization
- Firebase synchronization verification
- Cross-platform compatibility testing

### Bug Fixes and Improvements Made During Development:
- UI overflow issues resolved for long Malay text
- Localization consistency across all pages
- Form validation enhancements (mandatory phone number)
- Score display accuracy (removing unwanted rounding)
- Animation improvements for better user feedback
- BMI category standardization to Malaysian guidelines

---

## Key Technical Achievements

1. **Cross-Platform Deployment**: Single codebase running on Android, iOS, and desktop platforms
2. **Offline-First Architecture**: Full functionality without internet connection
3. **Bilingual Support**: Complete English/Malay localization with 1600+ strings
4. **ML Integration**: Local machine learning prediction without server dependency
5. **Clinical Validation**: Implemented standardized GDS, IADL, and ADL assessments
6. **Custom Dietary Tool**: Developed MY-MINDD assessment adapted for Malaysian cuisine
7. **Real-Time Sync**: Firebase integration for cloud data backup and analysis
8. **Responsive UI**: Adaptive layouts for various screen sizes and orientations

---

## Skills Demonstrated

### Technical Skills:
- **Flutter/Dart Development**: Advanced widget composition, state management, animations
- **Database Design**: SQL schema design, ORM usage (Drift), data modeling
- **Firebase Integration**: Cloud Firestore, real-time synchronization, offline persistence
- **Machine Learning**: Feature engineering, model implementation, probability calibration
- **UI/UX Design**: Material Design, accessibility, responsive layouts
- **Localization**: Multi-language support, dynamic string management
- **Version Control**: Git workflow, collaborative development

### Soft Skills:
- **Healthcare Domain Knowledge**: Understanding of cognitive assessments and health metrics
- **Field Research**: Data collection with elderly populations in clinical settings
- **Problem-Solving**: Debugging, optimization, and user feedback implementation
- **Documentation**: Code documentation, user guides, technical reports
- **Cross-Cultural Communication**: Working with Malay and English-speaking users

---

## Impact and Outcomes

- Successfully deployed application for MCI risk screening in Malaysian elderly population
- Collected research data from multiple healthcare facilities
- Enabled offline data collection in areas with limited connectivity
- Provided personalized health recommendations to users
- Contributed to cognitive health research through standardized digital assessments

---

## Future Enhancement Possibilities

1. Integration with wearable devices for activity tracking
2. Longitudinal tracking for cognitive decline monitoring
3. Healthcare provider dashboard for patient management
4. Additional language support (Mandarin, Tamil)
5. Voice input for accessibility improvements
6. PDF report generation for clinical documentation
7. Integration with electronic health records (EHR)

---

## Conclusion

This MCI Risk Assessment Application represents a comprehensive digital health solution that combines clinical expertise with modern mobile technology. From initial concept through development, testing, and field deployment, the project demonstrates full-stack mobile development capabilities, healthcare domain understanding, and the ability to deliver user-centered solutions for real-world health challenges. The application serves as a valuable tool for cognitive health screening while providing a foundation for future research and development in the digital health space.

---

*Total Development Period: 20+ weeks of internship*
*Lines of Code: ~15,000+ lines of Dart code*
*Database Tables: 8 tables with full CRUD operations*
*Assessment Items: 100+ questionnaire items across all modules*
*Food Items: 70+ Malaysian food items with serving guides*
*Localization Strings: 1,600+ bilingual translations*
