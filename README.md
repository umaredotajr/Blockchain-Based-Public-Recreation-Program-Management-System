# Blockchain-Based Public Recreation Program Management System

A comprehensive smart contract system for managing municipal recreation programs on the Stacks blockchain using Clarity.

## Overview

This system consists of five interconnected smart contracts that manage different aspects of public recreation programs:

1. **Youth Sports League Contract** - Team registration, scheduling, and facility allocation
2. **Senior Citizen Program Contract** - Activity coordination and service management for elderly community members
3. **Summer Camp Registration Contract** - Enrollment and payment processing for municipal recreation programs
4. **Community Center Class Scheduling Contract** - Management of fitness classes, art programs, and educational workshops
5. **Athletic Field Reservation Contract** - Public sports facility usage coordination and maintenance scheduling

## Features

### Youth Sports League Management
- Team registration with player rosters
- Season scheduling and game coordination
- Facility allocation and conflict resolution
- League standings and statistics tracking

### Senior Citizen Program Management
- Activity registration and capacity management
- Service coordination for elderly participants
- Health and safety requirement tracking
- Transportation arrangement support

### Summer Camp Registration
- Multi-session camp enrollment
- Payment processing and fee management
- Age-appropriate program assignment
- Emergency contact and medical information storage

### Community Center Class Scheduling
- Class creation and instructor assignment
- Participant enrollment with capacity limits
- Equipment and room resource allocation
- Recurring schedule management

### Athletic Field Reservation
- Field booking and availability management
- Maintenance schedule coordination
- Usage fee calculation and collection
- Weather-related cancellation handling

## Contract Architecture

Each contract operates independently with the following common patterns:

- **Access Control**: Admin-only functions for system management
- **Data Validation**: Input validation and error handling
- **State Management**: Efficient storage of program data
- **Event Logging**: Transaction history and audit trails

## Data Types

### Common Data Structures
- \`uint\` - Numeric identifiers and counters
- \`principal\` - User and admin addresses
- \`string-ascii\` - Names, descriptions, and text data
- \`bool\` - Status flags and boolean states
- \`optional\` - Nullable data fields

### Custom Data Maps
- Program registrations and participant data
- Scheduling and availability information
- Payment and fee tracking
- Resource allocation and usage statistics

## Error Codes

Each contract implements standardized error codes:
- \`u100-u199\` - Access control errors
- \`u200-u299\` - Input validation errors
- \`u300-u399\` - State management errors
- \`u400-u499\` - Business logic errors

## Security Features

- Multi-signature admin controls
- Input sanitization and validation
- Overflow protection for numeric operations
- Access control for sensitive operations

## Testing

Comprehensive test suite using Vitest covering:
- Contract deployment and initialization
- User registration and management
- Scheduling and reservation logic
- Payment processing and fee calculation
- Error handling and edge cases

## Deployment

1. Install dependencies: \`npm install\`
2. Run tests: \`npm test\`
3. Deploy contracts: \`clarinet deploy\`

## Usage Examples

### Register a Youth Sports Team
\`\`\`clarity
(contract-call? .youth-sports-league register-team "Eagles" u10 u16)
\`\`\`

### Book an Athletic Field
\`\`\`clarity
(contract-call? .athletic-field-reservation reserve-field u1 u1640995200 u7200)
\`\`\`

### Enroll in Summer Camp
\`\`\`clarity
(contract-call? .summer-camp-registration enroll-camper "John Doe" u8 u1)
\`\`\`

## License

MIT License - See LICENSE file for details
