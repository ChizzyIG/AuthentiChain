# AuthentiChain

A decentralized digital certification and tracking smart contract built on Stacks, secured by Bitcoin.

## Overview

AuthentiChain provides an immutable, transparent platform for issuing, verifying, and tracking digital certificates throughout their lifecycle. By leveraging blockchain technology, it creates a trustless certification ecosystem where issuers, validators, and bearers can authenticate credentials, track ownership transitions, and maintain comprehensive verification records.

## Features

- **Certificate Issuance**: Create new certificates with complete origin and destination metadata
- **State Management**: Track certificates through issuance, review, transfer, and attestation states
- **Bearer Transfer**: Securely transfer certificate ownership between verified delegates
- **Activity Tracking**: Comprehensive, immutable audit trail of all certificate activities and verifications
- **Delegate Verification**: Issuers can authorize trusted delegates to manage their certificates
- **Bitcoin-Backed Security**: All transactions are secured by Bitcoin's proof-of-work

## Certificate States

| State | Code | Description |
|-------|------|-------------|
| Issued | `u0` | Certificate created and recorded at origin site |
| Reviewed | `u1` | Certificate authenticity reviewed and confirmed |
| Transferred | `u2` | Certificate ownership transferred to new bearer |
| Attested | `u3` | Certificate fully attested by authorized validator |

## Core Functions

### Public Functions

#### `issue-certificate`
Creates a new certificate on the blockchain and returns its unique identifier.
```clarity
(issue-certificate 
    (certificate-info (string-ascii 100))
    (origin-site (string-ascii 100))
    (target-site (string-ascii 100)))
```

#### `update-certificate-state`
Updates the certificate to a new state in its verification lifecycle.
```clarity
(update-certificate-state 
    (certificate-id uint)
    (updated-state uint)
    (site (string-ascii 100))
    (annotation (string-ascii 256)))
```

#### `transfer-certificate`
Transfers certificate ownership to a different bearer.
```clarity
(transfer-certificate 
    (certificate-id uint)
    (new-bearer principal)
    (site (string-ascii 100))
    (annotation (string-ascii 256)))
```

#### `verify-delegate`
Authorizes a delegate to manage your certificates.
```clarity
(verify-delegate (delegate principal))
```

#### `revoke-delegate`
Revokes a delegate's management privileges.
```clarity
(revoke-delegate (delegate principal))
```

### Read-Only Functions

- `get-certificate`: Retrieve complete certificate information by ID
- `get-activity`: Access specific entry in certificate's activity trail
- `get-activity-count`: Get total number of activities for a certificate
- `check-delegate-status`: Verify if a delegate is authorized by an issuer

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| `u100` | `err-authority-only` | Operation restricted to contract authority |
| `u101` | `err-certificate-not-found` | Certificate ID does not exist in database |
| `u102` | `err-access-restricted` | Caller lacks necessary authorization |
| `u103` | `err-certificate-exists` | Certificate already exists in system |
| `u104` | `err-invalid-state` | Invalid state code provided |

## Use Cases

- **Educational Credentials**: Issue and verify academic degrees, diplomas, and transcripts
- **Professional Licenses**: Manage medical licenses, bar admissions, and certifications
- **Training Certificates**: Track completion of courses, workshops, and training programs
- **Identity Documents**: Issue digital identity credentials and verification badges
- **Skill Certifications**: Verify technical skills, language proficiency, and competencies
- **Awards & Achievements**: Document honors, awards, and recognitions
- **Membership Cards**: Issue digital membership credentials for organizations
- **Event Tickets**: Create verifiable event access certificates
- **Insurance Policies**: Issue and track digital policy certificates
- **Property Deeds**: Manage digital property ownership certificates

## Security Features

- Only current bearers or verified delegates can update certificates
- All activity trail entries are permanently immutable
- Complete ownership chain documented on-chain
- Issuer-controlled delegate verification system
- Bitcoin-level security through Stacks blockchain

## Certification Workflow

1. **Issuer** creates certificate at point of origin
2. **Reviewer** validates authenticity and updates state
3. **Bearer** receives certificate transfer with activity entry
4. **Delegate** progresses certificate through transfer states
5. **Validator** provides final attestation and verification
6. **Stakeholders** can verify complete certificate history on-chain

## Getting Started

### For Certificate Issuers
1. Deploy contract or connect to existing deployment
2. Issue certificates using `issue-certificate`
3. Authorize trusted delegates with `verify-delegate`
4. Monitor certificates throughout their lifecycle

### For Certificate Bearers
1. Receive certificate ownership via `transfer-certificate`
2. Update certificate state as needed
3. Transfer to next bearer when required

### For Verifiers
1. Obtain certificate ID (via QR code, URL, or reference number)
2. Use `get-certificate` to view current status
3. Use `get-activity` to examine complete history
4. Verify authenticity by checking issuer address

## Integration Methods

Certificates can be authenticated using:
- **QR Codes**: Scannable codes on physical or digital certificates
- **Deep Links**: URL-based verification for web and mobile
- **API Integration**: RESTful API for system-to-system verification
- **Digital Wallets**: Store certificates in blockchain wallets
- **Email Links**: Verification links sent to recipients
- **Mobile Apps**: Dedicated verification applications
- **Web Portals**: Online verification dashboards

## Benefits

✅ **Immutable Records**: Cannot be altered, forged, or deleted  
✅ **Instant Verification**: Real-time authenticity checking worldwide  
✅ **Trustless System**: No central authority or intermediary needed  
✅ **Bitcoin Security**: Protected by world's most secure blockchain  
✅ **Cost Effective**: Lower costs than traditional paper certificates  
✅ **Global Accessibility**: Verify credentials from anywhere  
✅ **Perpetual Validity**: Records survive organizational changes  
✅ **Privacy Preserved**: Only necessary information exposed  

## Implementation Example

```clarity
;; Issue a university degree
(issue-certificate 
    "Bachelor of Science in Computer Science - Class of 2024"
    "University of Technology - Main Campus"
    "Graduate Records Office")

;; Review and verify the credential
(update-certificate-state 
    u1 
    STATE-REVIEWED 
    "Registrar's Office"
    "Verified against student records and transcripts")

;; Transfer to graduate
(transfer-certificate 
    u1 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    "Digital Credentials Portal"
    "Certificate transferred to graduate's digital wallet")
```

## Best Practices

1. **Comprehensive Details**: Include all relevant information in certificate info field
2. **Detailed Annotations**: Use descriptive notes for all state changes
3. **Delegate Vetting**: Only verify trusted and authorized delegates
4. **Site Documentation**: Record precise locations for audit purposes
5. **Immediate Issuance**: Issue certificates promptly after credential earned
6. **Regular Monitoring**: Track certificate status and activity regularly

## Real-World Applications

### Educational Institutions
- Issue tamper-proof digital diplomas
- Eliminate transcript fraud
- Enable instant employer verification
- Reduce administrative overhead

### Professional Organizations
- Issue digital licenses and certifications
- Track renewal and continuing education
- Enable real-time credential verification
- Maintain lifelong credential records

### Employers
- Verify candidate credentials instantly
- Eliminate resume fraud
- Streamline hiring processes
- Build verified talent pools

### Government Agencies
- Issue digital identity documents
- Manage professional licenses
- Track regulatory compliance
- Enable citizen services
