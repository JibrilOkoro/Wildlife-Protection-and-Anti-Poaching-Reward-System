A blockchain-powered platform that incentivizes wildlife protection through verified incident reporting and smart contract rewards.

## 🌍 Overview

This Clarity smart contract creates a decentralized system for:
- 📍 Anonymous geo-tagged incident reporting
- 💰 Automated bounty rewards for verified tips
- 🐘 Digital animal tracking and health monitoring
- 👮 Ranger verification and reputation system
- 💸 Community-funded conservation efforts

## 🚀 Features

### 🎯 Core Functionality
- **Incident Reporting**: Submit anonymous reports with GPS coordinates
- **Smart Rewards**: Automated STX payouts for verified incidents
- **Animal Registry**: Track wildlife with digital IDs and health status
- **Ranger Network**: Verified rangers can validate reports and manage animals
- **Bounty Pool**: Community donations fund the reward system
- **Ranger Staking**: Rangers can stake STX to earn additional rewards and build reputation
- **Animal Sponsorship**: Community members can sponsor specific animals, contributing to the bounty pool

- **Conservation Grants**: Rangers can submit proposals for conservation projects funded from the bounty pool

- **Ranger Certifications**: Verified rangers can apply for advanced certifications to enhance their expertise and reputation

### 🔐 Security
- Principal-based authentication
- Ranger verification system
- Incident validation requirements
- Secure escrow for rewards
- Ranger staking mechanism for enhanced trust

## 📋 Usage

### For Reporters
```clarity
;; Report a poaching incident
(contract-call? .wildlife-protection report-incident 
    -25123456    ;; latitude (microdegrees)
    28987654     ;; longitude (microdegrees)
    "poaching"   ;; incident type
    "Saw illegal hunting activity near waterhole")

;; Claim reward after verification
(contract-call? .wildlife-protection claim-reward 1)
```

### For Rangers
```clarity
;; Register as a ranger
(contract-call? .wildlife-protection register-ranger "John Ranger")

;; Register an animal
(contract-call? .wildlife-protection register-animal 
    "elephant" 
    "ELE-001" 
    -25123456 
    28987654)

;; Verify an incident (rangers only)
(contract-call? .wildlife-protection verify-incident 1 u1000000)
```

### For Donors
```clarity
;; Donate to bounty pool
(contract-call? .wildlife-protection donate-to-bounty-pool u5000000)

;; Create specific bounty
(contract-call? .wildlife-protection create-bounty 1 u2000000)

;; Stake STX for additional rewards
(contract-call? .wildlife-protection stake-for-rewards u1000000)

;; Claim staking rewards
(contract-call? .wildlife-protection claim-stake-rewards 1)

;; Sponsor an animal
(contract-call? .wildlife-protection sponsor-animal 1 u1000000)
```

## 🗺️ Data Structures

### Incidents
- Reporter identity
- GPS coordinates (lat/lon in microdegrees)
- Incident type and description
- Verification status and reward amount
- Timestamp and claim status

### Animals
- Species and unique tag ID
- Current location coordinates
- Health status updates
- Assigned ranger
- Last update timestamp

### Rangers
- Name and verification status
- Total verifications performed
- Reputation score
- Verification privileges

## 🔍 Read-Only Functions

```clarity
;; Get incident details
(contract-call? .wildlife-protection get-incident 1)

;; Get animal information
(contract-call? .wildlife-protection get-animal 1)

;; Check ranger status
(contract-call? .wildlife-protection get-ranger 'SP123...)

;; View bounty pool balance
(contract-call? .wildlife-protection get-bounty-pool)

;; Get statistics
(contract-call? .wildlife-protection get-total-incidents)
(contract-call? .wildlife-protection get-total-animals)
(contract-call? .wildlife-protection get-total-stakes)

;; Check ranger stake
(contract-call? .wildlife-protection get-ranger-stake 'SP123...)

;; Get animal sponsorship details
(contract-call? .wildlife-protection get-animal-sponsorship 1 'SP123...)
```

## 🎮 Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js for testing

### Setup
```bash
# Clone repository
git clone <repo-url>
cd wildlife-protection-system

# Check contract syntax
clarinet check

# Run tests
npm install
npm test
```

### Contract Deployment
```bash
# Deploy to testnet
clarinet integrate

# Deploy to mainnet
clarinet deploy --network mainnet
```

## 🌟 Key Benefits

- **🎯 Incentivized Reporting**: Rewards encourage community participation
- **⚡ Fast Response**: Real-time incident alerts to rangers
- **📊 Transparent Tracking**: All activities recorded on blockchain
- **💎 Community Funded**: Donations directly support conservation
- **🔒 Anonymous Safety**: Protect reporter identities
- **📈 Reputation System**: Build trust through verified actions
- **🔒 Staking Mechanism**: Rangers stake STX to demonstrate commitment and earn rewards

- **🏆 Proactive Conservation**: Grants enable long-term wildlife protection initiatives

- **📜 Certification System**: Rangers can earn certifications to boost their reputation and unlock advanced features

## 🚨 Error Codes

- `u100`: ERR_UNAUTHORIZED - Access denied
- `u101`: ERR_INVALID_INCIDENT - Invalid incident data
- `u102`: ERR_INCIDENT_NOT_FOUND - Incident doesn't exist
- `u103`: ERR_ALREADY_VERIFIED - Incident already verified
- `u104`: ERR_INSUFFICIENT_FUNDS - Not enough STX
- `u105`: ERR_ANIMAL_NOT_FOUND - Animal doesn't exist
- `u106`: ERR_ALREADY_CLAIMED - Reward already claimed
- `u107`: ERR_INVALID_LOCATION - GPS coordinates out of range
- `u112`: ERR_INSUFFICIENT_STAKE - Stake amount too low
- `u113`: ERR_STAKE_NOT_FOUND - Stake does not exist

- `u114`: ERR_GRANT_NOT_FOUND - Grant does not exist

- `u115`: ERR_CERTIFICATION_NOT_FOUND - Certification does not exist

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit pull request

## 📄 License

MIT License - Support wildlife conservation through open source! 🐾

### 🏆 Conservation Grants

- **Proactive Funding**: Rangers can apply for grants to fund conservation projects

- **Community Impact**: Utilizes bounty pool funds for long-term wildlife protection

- **Transparent Process**: Owner approval ensures responsible allocation

#### Usage

##### For Rangers

```clarity
;; Submit a conservation grant proposal
(contract-call? .wildlife-protection submit-conservation-grant
    "Habitat Restoration Project"
    "Restoring degraded elephant habitats in protected areas"
    u5000000)
```

##### For Contract Owner

```clarity
;; Approve a grant proposal
(contract-call? .wildlife-protection approve-conservation-grant 1)

;; Fund an approved grant
(contract-call? .wildlife-protection fund-conservation-grant 1)

##### For Rangers

```clarity
;; Apply for a certification
(contract-call? .wildlife-protection apply-for-certification "Advanced Wildlife Tracking")
```

##### For Contract Owner

```clarity
;; Approve a certification application
(contract-call? .wildlife-protection approve-certification 1)
```
```

#### Data Structures

### Conservation Grants

- Ranger identity and project details

- Requested funding amount

- Approval and funding status

- Submission timestamp

### Ranger Certifications

- Ranger identity and certification type

- Approval status and timestamp

#### Read-Only Functions

```clarity
;; Get grant details
(contract-call? .wildlife-protection get-conservation-grant 1)

;; Get total number of grants
(contract-call? .wildlife-protection get-total-grants)

;; Get certification details
(contract-call? .wildlife-protection get-certification 1)

;; Get total number of certifications
(contract-call? .wildlife-protection get-total-certifications)
```

---

**Together we can protect wildlife and preserve our planet's biodiversity! 🌍🦏🐘**
