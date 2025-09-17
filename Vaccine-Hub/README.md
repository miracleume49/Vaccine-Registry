# VaxTrace: Blockchain-Based Vaccine Supply Chain & Immunization Management System

## Overview

VaxTrace is a decentralized platform built on the Stacks blockchain for comprehensive vaccine supply chain management, patient immunization tracking, and healthcare compliance. The system provides end-to-end traceability from vaccine manufacturing through patient administration, ensuring data integrity, regulatory compliance, and patient safety through blockchain technology.

## Core Capabilities

- **Pharmaceutical Supply Chain Transparency**: Complete batch lifecycle management with cryptographic verification
- **Cold-Chain Monitoring**: Real-time temperature monitoring and compliance enforcement
- **Patient Vaccination Records**: Automated dose scheduling, validation, and immunization history tracking
- **Healthcare Provider Authentication**: Role-based access control with license validation
- **Multi-Facility Inventory Management**: Cross-facility distribution tracking and inventory management
- **Regulatory Compliance**: Automated audit trail generation and compliance reporting
- **Anti-Counterfeiting**: Cryptographic batch verification to prevent counterfeit vaccines
- **Adverse Event Reporting**: Integrated pharmacovigilance and safety monitoring
- **Privacy Protection**: Secure cross-facility patient record sharing with data protection

## System Architecture

### Data Structures

#### Vaccine Batch Registry
- **batch-identifier**: Unique 32-character batch ID
- **manufacturing-company**: Vaccine manufacturer name
- **vaccine-product-name**: Product identification
- **manufacturing-timestamp**: Production date
- **expiration-timestamp**: Expiry date
- **available-dose-count**: Current inventory level
- **current-storage-temperature**: Real-time temperature monitoring
- **operational-status**: Batch status (active/compromised/expired)
- **temperature-violation-count**: Cold-chain breach tracking
- **current-storage-facility**: Storage location
- **quality-assurance-notes**: QA documentation

#### Patient Vaccination Records
- **patient-identifier**: Unique patient ID
- **immunization-timeline**: Complete vaccination history (up to 10 entries)
- **cumulative-doses-administered**: Total dose count
- **reported-adverse-reactions**: Safety monitoring (up to 5 entries)
- **medical-contraindication-notes**: Medical restrictions

#### Healthcare Provider Authorization
- **professional-role-designation**: Provider role (doctor, nurse, etc.)
- **primary-affiliated-facility**: Associated healthcare facility
- **professional-license-expiry**: License validation date

#### Healthcare Facility Registration
- **physical-facility-address**: Facility location
- **maximum-storage-capacity**: Storage limits
- **current-inventory-level**: Current stock
- **temperature-monitoring-log**: Historical temperature data (up to 100 entries)

## System Constants

### Temperature Management
- **Minimum Storage Temperature**: -70°C
- **Maximum Storage Temperature**: 8°C
- **Cold-Chain Violation Threshold**: 2 violations maximum

### Dosing Parameters
- **Required Dose Interval**: 21 blocks minimum between doses
- **Maximum Patient Dose Limit**: 4 doses per patient
- **Minimum String Input Length**: 1 character

## Access Control

### System Administrator
- Complete system configuration access
- Healthcare provider registration
- Facility registration and management
- System parameter updates

### Certified Healthcare Providers
- Vaccine batch creation and management
- Patient vaccination administration
- Temperature breach reporting
- Adverse event documentation

### Read-Only Access
- Batch eligibility verification
- Patient vaccination history retrieval
- Provider certification status checking
- Facility information access

## Core Functions

### Administrative Functions

#### `update-system-administrator`
Updates the system administrator principal with validation checks.

**Parameters:**
- `new-administrator-principal`: New administrator wallet address

**Validations:**
- Current administrator access required
- Valid principal address
- Cannot self-administer

#### `register-new-healthcare-provider`
Registers authorized healthcare providers with role-based permissions.

**Parameters:**
- `provider-principal`: Provider wallet address
- `professional-role`: Role designation (max 20 characters)
- `affiliated-facility`: Primary facility name (max 100 characters)
- `license-expiry-date`: License expiration timestamp

#### `register-new-healthcare-facility`
Registers healthcare facilities with capacity management.

**Parameters:**
- `facility-name`: Facility identifier (max 100 characters)
- `facility-address`: Physical location (max 200 characters)
- `storage-capacity`: Maximum storage capacity

### Vaccine Management Functions

#### `create-new-vaccine-batch`
Creates new vaccine batches with comprehensive validation.

**Parameters:**
- `batch-id`: Unique batch identifier (max 32 characters)
- `manufacturer-name`: Manufacturing company (max 50 characters)
- `product-name`: Vaccine product name (max 50 characters)
- `production-date`: Manufacturing timestamp
- `expiry-date`: Expiration timestamp
- `initial-doses`: Initial dose count
- `storage-temp`: Storage temperature
- `storage-location`: Storage facility name

**Validations:**
- Provider certification required
- Unique batch ID enforcement
- Future expiry date validation
- Temperature compliance checking
- Positive dose count verification

#### `modify-batch-operational-status`
Updates batch operational status for lifecycle management.

**Parameters:**
- `batch-id`: Target batch identifier
- `updated-status`: New operational status

#### `log-temperature-breach-incident`
Records cold-chain violations with automatic status updates.

**Parameters:**
- `batch-id`: Affected batch identifier
- `breach-temperature`: Temperature during breach

**Automatic Actions:**
- Increments violation counter
- Changes status to "compromised" if threshold exceeded

### Patient Management Functions

#### `administer-patient-vaccination`
Records patient vaccinations with comprehensive validation and scheduling.

**Parameters:**
- `patient-id`: Patient identifier (max 32 characters)
- `vaccine-batch-id`: Source batch identifier
- `facility-location`: Administration facility name

**Validations:**
- Provider certification verification
- Batch availability and eligibility
- Dose interval compliance
- Maximum dose limit enforcement
- Expiry date checking

**Automatic Actions:**
- Decrements batch inventory
- Updates patient vaccination timeline
- Schedules next dose if applicable

#### `document-adverse-reaction`
Records adverse events for pharmacovigilance monitoring.

**Parameters:**
- `patient-id`: Patient identifier
- `reaction-description`: Detailed reaction description (max 200 characters)

## Read-Only Query Functions

### `get-system-administrator-principal`
Returns the current system administrator principal.

### `check-provider-certification-status`
Validates healthcare provider certification and license status.

**Parameters:**
- `provider-wallet`: Provider principal address

**Returns:** Boolean certification status

### `retrieve-vaccine-batch-details`
Retrieves complete batch information for verification.

**Parameters:**
- `batch-id`: Batch identifier

**Returns:** Complete batch record or none

### `retrieve-patient-vaccination-history`
Accesses patient immunization records for clinical review.

**Parameters:**
- `patient-id`: Patient identifier

**Returns:** Complete vaccination history or none

### `retrieve-healthcare-facility-information`
Retrieves facility registration and capacity information.

**Parameters:**
- `facility-name`: Facility identifier

**Returns:** Facility details or none

### `verify-batch-administration-eligibility`
Validates batch suitability for patient administration.

**Parameters:**
- `batch-id`: Batch identifier

**Returns:** Boolean eligibility status

**Eligibility Criteria:**
- Active operational status
- Available doses > 0
- Not expired
- Cold-chain compliance maintained

## Error Handling

The system implements comprehensive error handling with specific error codes:

- **ERR-ACCESS-DENIED (100)**: Insufficient permissions
- **ERR-INVALID-BATCH-INFORMATION (101)**: Invalid batch data
- **ERR-DUPLICATE-BATCH-IDENTIFIER (102)**: Batch ID already exists
- **ERR-BATCH-RECORD-NOT-EXISTS (103)**: Batch not found
- **ERR-INVENTORY-SHORTAGE (104)**: Insufficient doses available
- **ERR-PATIENT-DATA-INVALID (105)**: Invalid patient information
- **ERR-VACCINATION-ALREADY-RECORDED (106)**: Duplicate vaccination entry
- **ERR-COLD-CHAIN-BREACH (107)**: Temperature compliance violation
- **ERR-EXPIRED-VACCINE-BATCH (108)**: Batch past expiry date
- **ERR-UNREGISTERED-FACILITY (109)**: Facility not registered
- **ERR-MAXIMUM-DOSES-EXCEEDED (110)**: Patient dose limit reached
- **ERR-INSUFFICIENT-DOSE-INTERVAL (111)**: Minimum interval not met
- **ERR-ADMINISTRATOR-ONLY (112)**: Administrator access required
- **ERR-MALFORMED-INPUT (113)**: Invalid input format
- **ERR-FUTURE-DATE-REQUIRED (114)**: Date must be in future
- **ERR-STORAGE-CAPACITY-INVALID (115)**: Invalid storage capacity
- **ERR-PRINCIPAL-ADDRESS-INVALID (116)**: Invalid wallet address
- **ERR-SELF-ADMINISTRATION-FORBIDDEN (117)**: Cannot self-administer

## Security Features

### Access Control
- Role-based permissions with license validation
- Principal-based authentication
- Time-based license expiry checking

### Data Integrity
- Cryptographic batch verification
- Immutable blockchain storage
- Comprehensive audit trails

### Cold-Chain Protection
- Real-time temperature monitoring
- Automatic violation tracking
- Batch status management

### Patient Safety
- Dose interval enforcement
- Maximum dose limitations
- Adverse event tracking
- Expiry date validation

## Deployment Requirements

### Blockchain Platform
- Stacks blockchain compatibility
- Clarity smart contract support

### System Requirements
- Minimum block height validation
- Current timestamp access
- Map storage capabilities

### Integration Points
- Healthcare facility systems
- Temperature monitoring devices
- Patient management systems
- Regulatory reporting platforms

## Usage Guidelines

### Initial Setup
1. Deploy smart contract to Stacks blockchain
2. Set system administrator
3. Register healthcare facilities
4. Register authorized providers

### Operational Workflow
1. **Batch Creation**: Manufacturers create vaccine batches
2. **Distribution**: Facilities receive and store vaccines
3. **Temperature Monitoring**: Continuous cold-chain surveillance
4. **Patient Administration**: Certified providers administer vaccines
5. **Record Management**: Automatic patient record updates
6. **Safety Monitoring**: Adverse event documentation
7. **Compliance Reporting**: Automated audit trail generation

### Best Practices
- Regular license renewal for providers
- Proactive temperature monitoring
- Timely adverse event reporting
- Batch eligibility verification before administration
- Regular system audit and compliance reviews

## Compliance and Regulatory Support

### Audit Trail Generation
- Complete transaction history
- Immutable record keeping
- Timestamped event logging

### Regulatory Reporting
- Automated compliance documentation
- Adverse event aggregation
- Cold-chain violation reporting

### Data Privacy
- Patient identifier protection
- Role-based data access
- Secure cross-facility sharing