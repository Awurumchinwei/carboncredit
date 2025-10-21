# 🌍 Carbon Credit - Decentralized Carbon Offset Marketplace

## Overview

**Carbon Credit** is a revolutionary, production-ready Clarity smart contract that creates a transparent, verifiable marketplace for carbon offset credits. It enables project developers to tokenize carbon reduction efforts, verifiers to authenticate projects, and individuals/companies to purchase and retire credits to offset their carbon footprint—all on-chain with complete transparency.

## 🎯 Revolutionary Innovation

### The Climate Crisis Problem:

**Traditional Carbon Markets:**
- ❌ Opaque verification processes
- ❌ High intermediary fees (30-40%)
- ❌ Double-counting of credits
- ❌ Fraud and fake projects
- ❌ Inaccessible to small buyers
- ❌ No transparency in retirement
- ❌ Slow settlement (weeks/months)

**Carbon Credit Solutions:**
✅ Blockchain-verified authenticity  
✅ Transparent project verification  
✅ Zero intermediary fees (peer-to-peer)  
✅ Permanent retirement records  
✅ Accessible to everyone (min 0.1 STX)  
✅ Real-time transparency  
✅ Instant settlement  

## 🌟 Groundbreaking Features

### 1. **Verified Carbon Projects**
Multi-layer verification system:
- Project registration with detailed information
- Third-party verifier authentication
- On-chain verification records
- Verification standards tracking (Verra, Gold Standard, etc.)
- Project type categorization (reforestation, renewable energy, etc.)

### 2. **Credit Lifecycle Management**
Complete tracking from issuance to retirement:
- **Issuance**: Verified projects mint credits
- **Trading**: Marketplace for buying/selling
- **Transfer**: P2P credit transfers
- **Retirement**: Permanent offset claims
- All stages recorded immutably on-chain

### 3. **Decentralized Marketplace**
Efficient trading platform:
- Create listings with custom pricing
- Instant purchase execution
- Cancel listings anytime
- Transparent price discovery
- Historical pricing data
- Volume tracking

### 4. **Permanent Retirement Registry**
Verifiable offset claims:
- Credits permanently removed from circulation
- On-chain retirement certificates
- Reason/purpose documentation
- Corporate sustainability reporting
- Individual carbon neutrality claims

### 5. **Comprehensive Statistics**
Real-time market intelligence:
- Project-level metrics (holders, trades, volume)
- Average and last sale prices
- Total credits issued/retired
- Platform-wide volume
- Verifier statistics

### 6. **Multi-Role System**
Three distinct participant types:
- **Developers**: Create and manage carbon projects
- **Verifiers**: Authenticate project legitimacy
- **Holders**: Buy, trade, and retire credits

## 💡 Powerful Use Cases

### 1. **Reforestation Project**
```clarity
;; NGO registers tree planting project
(contract-call? .carbon-credit register-project
  u"Amazon Rainforest Restoration - 10,000 Hectares"
  u"Large-scale reforestation project in degraded Amazon rainforest areas. Each credit represents 1 ton of CO2 sequestered over 20 years through native tree species planting. Partnership with local communities for long-term monitoring."
  u"Para State, Brazil"
  "reforestation"
  u50000000               ;; 50,000 tons CO2 (50,000,000 with precision)
  "Verra VCS")
;; Returns: (ok u1)
```

### 2. **Verifier Authentication**
```clarity
;; Admin adds authorized verifier
(contract-call? .carbon-credit add-verifier
  'ST1VERIFIER...
  u"Green Standards International"
  u"ISO 14064 certified, UN CDM accredited verifier with 15 years experience in carbon project validation")

;; Verifier approves project
(contract-call? .carbon-credit verify-project u1)
```

### 3. **Credit Issuance**
```clarity
;; Developer issues verified credits
(contract-call? .carbon-credit issue-credits
  u1                      ;; project ID
  u10000000)             ;; 10,000 tons CO2
```

### 4. **Marketplace Trading**
```clarity
;; List credits for sale
(contract-call? .carbon-credit create-listing
  u1                      ;; project ID
  u5000000               ;; 5,000 tons
  u500000)               ;; 0.5 STX per ton

;; Purchase credits
(contract-call? .carbon-credit purchase-listing u1)
```

### 5. **Corporate Carbon Offsetting**
```clarity
;; Company retires credits for sustainability report
(contract-call? .carbon-credit retire-credits
  u1                      ;; project ID
  u1000000               ;; 1,000 tons CO2
  u"Q4 2025 carbon neutrality offset for TechCorp Inc. Scope 1 & 2 emissions compensation as per GHG Protocol standards.")
;; Returns retirement certificate ID
```

### 6. **Individual Carbon Neutrality**
```clarity
;; Individual offsets personal footprint
(contract-call? .carbon-credit retire-credits
  u1
  u15000                 ;; 15 tons (average annual personal footprint)
  u"Personal carbon neutrality 2025 - offsetting air travel, home energy, and vehicle emissions")
```

## 🏗️ Technical Architecture

### Core Data Structures

**Carbon Project**
```clarity
{
  developer: principal,              // Project creator
  name: string-utf8 100,             // Project name
  description: string-utf8 500,      // Detailed description
  location: string-utf8 100,         // Geographic location
  project-type: string-ascii 30,     // Type (reforestation, solar, etc.)
  total-credits: uint,               // Maximum credits available
  credits-issued: uint,              // Credits issued so far
  credits-retired: uint,             // Credits permanently retired
  verification-standard: string,     // Standard used (Verra, Gold, etc.)
  is-verified: bool,                 // Verification status
  verifier: optional principal,      // Who verified
  created-at: uint,                  // Creation block
  verified-at: optional uint         // Verification block
}
```

**Marketplace Listing**
```clarity
{
  seller: principal,                 // Listing creator
  project-id: uint,                  // Which project's credits
  amount: uint,                      // Credits for sale
  price-per-credit: uint,            // Price per ton CO2
  total-price: uint,                 // Total listing price
  is-active: bool,                   // Active status
  created-at: uint,                  // Listing creation
  sold-at: optional uint             // Sale completion
}
```

**Retirement Record**
```clarity
{
  project-id: uint,                  // Project credits from
  amount: uint,                      // Credits retired
  retired-by: principal,             // Who retired them
  retired-at: uint,                  // When retired
  reason: string-utf8 200            // Purpose/reason
}
```

**Verifier Profile**
```clarity
{
  name: string-utf8 100,             // Verifier name
  accreditation: string-utf8 200,    // Credentials
  projects-verified: uint,           // Total verified
  is-active: bool,                   // Active status
  added-at: uint                     // Registration date
}
```

**Project Statistics**
```clarity
{
  total-holders: uint,               // Unique credit holders
  total-trades: uint,                // Number of trades
  volume-traded: uint,               // Total STX volume
  average-price: uint,               // Average price per credit
  last-sale-price: uint              // Most recent sale price
}
```

## 📖 Complete Usage Guide

### For Project Developers

#### Step 1: Register Your Carbon Project
```clarity
(contract-call? .carbon-credit register-project
  u"Solar Farm - 50MW India"
  u"Utility-scale solar photovoltaic installation in Rajasthan providing clean energy to 25,000 homes. Displaces coal-based electricity generation. Annual reduction: 75,000 tons CO2."
  u"Rajasthan, India"
  "renewable-energy"
  u750000000             ;; 750,000 tons over 10 years
  "Gold Standard")
;; Returns: (ok u2) - your project ID
```

#### Step 2: Wait for Verification
Authorized verifier reviews and verifies your project.

#### Step 3: Issue Credits (After Verification)
```clarity
(contract-call? .carbon-credit issue-credits
  u2                     ;; your project ID
  u75000000)            ;; 75,000 tons CO2
;; Credits now in your balance
```

#### Step 4: Sell Credits
```clarity
(contract-call? .carbon-credit create-listing
  u2                     ;; project ID
  u25000000             ;; 25,000 tons
  u750000)              ;; 0.75 STX per ton
```

#### Optional: Update Project Info
```clarity
(contract-call? .carbon-credit update-project-description
  u2
  u"Updated description with new monitoring data...")
```

### For Verifiers

#### Step 1: Get Authorized (Admin Process)
Admin adds you as authorized verifier.

#### Step 2: Verify Projects
```clarity
(contract-call? .carbon-credit verify-project u2)
;; Project now verified and can issue credits
```

### For Credit Buyers/Traders

#### Step 1: Browse Projects
```clarity
;; View project details
(contract-call? .carbon-credit get-project u1)

;; Check project statistics
(contract-call? .carbon-credit get-project-stats u1)

;; Check available listings
(contract-call? .carbon-credit get-listing u1)
```

#### Step 2: Purchase Credits
```clarity
;; Buy from marketplace
(contract-call? .carbon-credit purchase-listing u1)
;; Credits transferred to your balance
```

#### Step 3: Check Your Balance
```clarity
(contract-call? .carbon-credit get-credit-balance u1 'ST1YOU...)
;; Returns your credit balance for project
```

#### Step 4: Retire Credits (Offset Carbon)
```clarity
(contract-call? .carbon-credit retire-credits
  u1                     ;; project ID
  u50000                ;; 50 tons CO2
  u"2025 annual carbon offset for small business operations including office energy, employee commutes, and shipping emissions.")
;; Returns retirement certificate ID
```

#### Optional: Transfer Credits
```clarity
(contract-call? .carbon-credit transfer-credits
  u1                     ;; project ID
  u10000                ;; 10 tons
  'ST1RECIPIENT...)     ;; recipient address
```

### For Marketplace Sellers

#### Create Listing
```clarity
(contract-call? .carbon-credit create-listing
  u1                     ;; project ID
  u100000               ;; 100 tons
  u600000)              ;; 0.6 STX per ton
```

#### Cancel Listing
```clarity
(contract-call? .carbon-credit cancel-listing u1)
;; Credits returned to your balance
```

## 💰 Economic Model

### Pricing
- **Minimum Price**: 0.1 STX per ton CO2 (100,000 microSTX)
- **Market-Driven**: Sellers set own prices
- **Price Discovery**: Average and last sale price tracking
- **No Platform Fees**: Direct peer-to-peer trading

### Credit Precision
- **Standard**: 1,000 units = 1 ton CO2
- **Example**: 50,000,000 = 50,000 tons

### Market Examples

**Reforestation Credits:**
- Typical Price: 0.5-1 STX/ton
- Project Size: 10,000-100,000 tons
- Duration: 20-30 years

**Renewable Energy:**
- Typical Price: 0.3-0.7 STX/ton
- Project Size: 50,000-1,000,000 tons
- Duration: 10-25 years

**Energy Efficiency:**
- Typical Price: 0.4-0.8 STX/ton
- Project Size: 5,000-50,000 tons
- Duration: 5-15
