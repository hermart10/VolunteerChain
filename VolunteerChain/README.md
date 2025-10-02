# VolunteerChain - Community Service Tracking Platform

## Overview
VolunteerChain is a blockchain platform that tracks volunteer work, rewards community service with CMT tokens, and coordinates community drives. Make your impact visible and get rewarded for helping others.

## Features

### 🤝 Service Tracking
- Log volunteer hours across multiple service areas
- Track impact points based on hours and beneficiaries
- Automatic token rewards for verified service

### 🎯 Community Drives
- Organizers create goal-based volunteer campaigns
- Track collective progress toward community goals
- Coordinate large-scale volunteer efforts

### 💰 Token Rewards
- **Education**: 4.5 CMT per service
- **Healthcare**: 5.5 CMT per service
- **Environment**: 6 CMT per service
- **Elderly Care**: 4 CMT per service

## Smart Contract Functions

### Public Functions
- `log-service` - Record volunteer hours and earn tokens
- `initiate-drive` - Create a new community volunteer drive
- `join-drive` - Sign up for an active community drive
- `set-volunteer-name` - Update your volunteer profile name

### Read-Only Functions
- `wallet-balance` - Check your CMT token balance
- `get-volunteer-profile` - View volunteer stats and rankings
- `get-service-record` - Retrieve service log details
- `get-drive-info` - View community drive information
- `get-participation` - Check drive participation status

### Admin Functions
- `verify-service` - Supervisor verification of volunteer logs

## Getting Started

1. Deploy the contract to Stacks blockchain
2. Set your volunteer name with `set-volunteer-name`
3. Start logging volunteer service hours
4. Join community drives or create your own

## Token Details
- **Name**: Community Token
- **Symbol**: CMT
- **Max Supply**: 80,000 CMT
- **Decimals**: 6

## Example Usage

```clarity
;; Log volunteer service
(contract-call? .volunteerchain log-service "education" "Tutored students in math" u3 u15)

;; Create a community drive
(contract-call? .volunteerchain initiate-drive "Beach Cleanup 2025" "Clean coastal areas" u200 u4)

;; Join a drive
(contract-call? .volunteerchain join-drive u1)
```

## Impact Calculation
Impact Points = (Hours × 100) + (Beneficiaries × 50)

Build your impact score to increase your volunteer rank and unlock recognition milestones.

## Benefits
- **Verifiable Service**: Blockchain-backed proof of volunteer work
- **Token Rewards**: Earn CMT for community contributions
- **Reputation Building**: Track your volunteer journey
- **Community Coordination**: Organize collective impact
