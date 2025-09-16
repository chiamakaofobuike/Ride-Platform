# InclusiveTransport - Blockchain-Powered Accessible Mobility Network

## Overview

InclusiveTransport is an innovative decentralized transportation platform that creates an inclusive ecosystem connecting individuals with diverse mobility requirements to verified accessible transport service providers. Built on the Stacks blockchain, this smart contract facilitates seamless ride booking, secure payment processing, and quality assurance through blockchain-based transparency and trustless transactions.

The platform addresses critical transportation gaps by implementing intelligent accessibility matching, automated payment settlements, community-driven quality control, and comprehensive governance mechanisms to ensure equitable mobility access for all users regardless of their physical capabilities.

## Features

### Core Functionality
- **Decentralized ride booking system** with accessibility-first matching
- **Secure blockchain-based payments** with automated settlement
- **Multi-tier accessibility support** for diverse mobility needs
- **Real-time journey tracking** and status management
- **Transparent provider verification** and quality scoring
- **Administrative governance controls** for platform maintenance

### Accessibility Features
- Wheelchair-accessible vehicle matching
- Vision assistance support
- Hearing assistance accommodation
- General mobility assistance services

## Smart Contract Architecture

### Data Structures

#### Passengers
- Profile management with accessibility requirements
- Emergency contact information
- Account balance tracking
- Registration verification

#### Service Providers
- Business registration and vehicle specifications
- Accessibility capability declarations
- Quality scoring system
- Revenue tracking and withdrawal management

#### Journey Management
- Real-time booking and status tracking
- Accessibility requirement matching
- Automated fare calculation and payment
- Journey lifecycle management

### Journey States
1. **Awaiting Provider** - Journey request created, waiting for provider acceptance
2. **Provider Confirmed** - Service provider has accepted the journey
3. **Passenger Pickup** - Provider is en route or picking up passenger
4. **Trip Completed** - Journey finished successfully
5. **Booking Cancelled** - Journey cancelled by passenger

## Installation and Deployment

### Prerequisites
- Stacks blockchain development environment
- Clarity smart contract compiler
- Stacks wallet for deployment

### Deployment Steps
1. Compile the smart contract using the Clarity compiler
2. Deploy to Stacks blockchain testnet for testing
3. Configure platform administrator address
4. Initialize platform operational status

## API Reference

### Public Functions

#### Passenger Functions

**register-new-passenger-account**
```clarity
(register-new-passenger-account 
  (passenger-full-name (string-ascii 50))
  (accessibility-requirements uint)
  (emergency-contact-number (string-ascii 15)))
```
Registers a new passenger with accessibility requirements and emergency contact information.

**deposit-funds-to-passenger-account**
```clarity
(deposit-funds-to-passenger-account (deposit-amount uint))
```
Allows passengers to deposit funds into their platform account for journey payments.

**create-accessible-journey-request**
```clarity
(create-accessible-journey-request
  (pickup-location-address (string-ascii 100))
  (destination-location-address (string-ascii 100))
  (required-accessibility-type uint)
  (preferred-pickup-time uint)
  (maximum-acceptable-fare uint))
```
Creates a new journey request with specific accessibility requirements.

**cancel-journey-booking**
```clarity
(cancel-journey-booking (target-journey-identifier uint))
```
Allows passengers to cancel their journey booking before completion.

#### Provider Functions

**register-transport-service-provider**
```clarity
(register-transport-service-provider
  (provider-company-name (string-ascii 50))
  (vehicle-description (string-ascii 30))
  (accessibility-capabilities uint)
  (vehicle-license-plate (string-ascii 20)))
```
Registers a new transport service provider with vehicle and accessibility specifications.

**accept-journey-booking**
```clarity
(accept-journey-booking (target-journey-identifier uint))
```
Allows verified providers to accept journey requests matching their capabilities.

**update-journey-progress-status**
```clarity
(update-journey-progress-status 
  (target-journey-identifier uint) 
  (updated-status-code uint))
```
Updates journey status throughout the trip lifecycle.

**withdraw-provider-earnings**
```clarity
(withdraw-provider-earnings (withdrawal-amount uint))
```
Allows providers to withdraw their accumulated earnings from completed journeys.

### Read-Only Functions

**retrieve-passenger-profile**
```clarity
(retrieve-passenger-profile (target-passenger-principal principal))
```
Returns passenger profile information and accessibility requirements.

**retrieve-provider-profile**
```clarity
(retrieve-provider-profile (target-provider-principal principal))
```
Returns service provider details and capabilities.

**retrieve-journey-details**
```clarity
(retrieve-journey-details (target-journey-identifier uint))
```
Returns comprehensive journey information including status and participants.

**check-passenger-balance**
```clarity
(check-passenger-balance (target-account-owner principal))
```
Returns current account balance for a passenger.

**check-provider-earnings**
```clarity
(check-provider-earnings (target-provider-principal principal))
```
Returns accumulated earnings for a service provider.

### Administrative Functions

**activate-platform-maintenance-mode**
```clarity
(activate-platform-maintenance-mode)
```
Puts the platform into maintenance mode (admin only).

**deactivate-platform-maintenance-mode**
```clarity
(deactivate-platform-maintenance-mode)
```
Removes maintenance mode and resumes normal operations (admin only).

**suspend-passenger-account**
```clarity
(suspend-passenger-account (target-passenger-principal principal))
```
Suspends a passenger account for policy violations (admin only).

**revoke-provider-certification-status**
```clarity
(revoke-provider-certification-status (target-provider-principal principal))
```
Revokes provider certification for quality or safety issues (admin only).

## Error Codes

- `u401` - Unauthorized access attempt
- `u404` - Resource not found
- `u409` - Duplicate entry error
- `u400` - Invalid input provided
- `u402` - Insufficient balance
- `u403` - Invalid operation
- `u503` - Service unavailable

## Security Features

### Access Control
- Principal-based authentication for all transactions
- Role-based permissions for passengers, providers, and administrators
- Platform administrator controls for emergency situations

### Data Integrity
- Input validation for all user-provided data
- Status validation for journey state transitions
- Balance verification before payment processing

### Financial Security
- Automated escrow system for journey payments
- Immediate settlement upon journey completion
- Protected withdrawal mechanisms for providers

## Usage Examples

### Passenger Journey Flow
1. Register passenger account with accessibility needs
2. Deposit funds into account
3. Create journey request with specific requirements
4. Wait for provider acceptance
5. Track journey progress
6. Automatic payment upon completion

### Provider Service Flow
1. Register as service provider with vehicle specifications
2. Browse available journey requests matching capabilities
3. Accept suitable journey bookings
4. Update journey status throughout trip
5. Receive automatic payment upon completion
6. Withdraw earnings when needed

## Contributing

This smart contract is designed to be extensible and community-driven. Potential areas for enhancement include:

- Advanced matching algorithms for optimal passenger-provider pairing
- Integration with external mapping and routing services
- Multi-token payment support
- Reputation and review systems
- Real-time communication features