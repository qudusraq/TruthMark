# TruthMark - Content Integrity Witness

## Overview

TruthMark is a blockchain-based content integrity attestation system built on Stacks. It allows journalists, researchers, content creators, and organizations to create immutable witnesses of content authenticity, combating misinformation and establishing verifiable records of information integrity.

## Features

- **Immutable Witnessing**: Create permanent records of content integrity
- **Timestamp Attestation**: Prove content existed in specific form at specific time
- **Guardian System**: Maintain control over witnessed content records
- **Multi-Witness**: Attest multiple pieces of content efficiently
- **Integrity Notes**: Add context and verification details
- **Transparent Verification**: Anyone can verify attestations

## Use Cases

### Journalism & Media
- Verify original reporting timestamps
- Establish photo/video authenticity
- Combat deepfakes and manipulated content
- Document breaking news as it happens
- Protect investigative journalism sources

### Research & Academia
- Timestamp research findings
- Establish data collection dates
- Verify experimental results
- Protect intellectual priority
- Combat plagiarism

### Legal & Compliance
- Document evidence collection
- Establish chain of custody
- Verify contract versions
- Timestamp legal communications
- Prove regulatory compliance

### Content Creation
- Protect original content
- Establish publication dates
- Combat content theft
- Verify version history
- Authenticate creative works

### Corporate & Enterprise
- Document policy versions
- Verify internal communications
- Establish audit trails
- Protect trade secrets
- Timestamp business decisions

## Smart Contract Functions

### Public Functions

#### `witness-content`
Create an immutable attestation of content integrity.

**Parameters:**
- `content-signature` (buff 32): SHA-256 hash of content
- `integrity-note` (string-ascii 256): Verification details

**Returns:** Attestation details with timestamp and block height

#### `inspect-attestation`
Verify and retrieve attestation details.

**Parameters:**
- `content-signature` (buff 32): Hash to inspect

**Returns:** Complete attestation record

#### `revise-note`
Update the integrity note (guardian only).

**Parameters:**
- `content-signature` (buff 32): Target content
- `new-note` (string-ascii 256): Updated note

#### `multi-witness`
Attest multiple pieces of content simultaneously.

**Parameters:**
- `content-signatures` (list 10): List of content hashes
- `integrity-notes` (list 10): Corresponding notes

### Admin Functions

#### `adjust-price`
Modify attestation pricing (authority only).

#### `control-witness`
Enable or disable witness system (authority only).

#### `claim-funds`
Withdraw accumulated fees (authority only).

### Read-Only Functions

- `retrieve-attestation`: Get attestation details
- `retrieve-guardian`: Get content guardian
- `attestation-exists`: Check if content is attested
- `retrieve-witness-tally`: Get witness count
- `retrieve-attestation-price`: Current price
- `retrieve-total-attestations`: System-wide count
- `is-witness-active`: System status
- `retrieve-system-status`: Complete system info
- `validate-signature`: Check hash format
- `retrieve-witness-metrics`: Witness statistics

## Getting Started

### Prerequisites

- Stacks wallet with STX balance
- Content to witness (any digital format)
- SHA-256 hashing capability
- Understanding of blockchain basics

### Quick Start Guide

1. **Prepare Content**: Have your content ready
2. **Generate Hash**: Create SHA-256 hash of content
3. **Write Note**: Prepare integrity note with context
4. **Submit Attestation**: Call `witness-content`
5. **Verify**: Use `inspect-attestation` to confirm

### Example: Witnessing an Article

```clarity
(contract-call? .truthmark witness-content 
  0xa3b5c7... 
  "Original article - Climate Report 2025 - Published by Daily News - Jan 15 2025")
```

### Example: Verifying Content

```clarity
(contract-call? .truthmark inspect-attestation 0xa3b5c7...)
```

## How It Works

### Content Witnessing Process

1. **Content Creation**: Create or obtain content
2. **Hash Generation**: Generate SHA-256 hash locally
3. **Attestation Submission**: Submit hash with integrity note
4. **Blockchain Recording**: Immutable record created
5. **Timestamp Lock**: Block height and time permanently recorded
6. **Verification Available**: Anyone can verify attestation

### Verification Process

1. **Obtain Original**: Get copy of content to verify
2. **Generate Hash**: Create SHA-256 hash
3. **Query Blockchain**: Check if hash is attested
4. **Compare Details**: Verify timestamp and notes
5. **Confirm Integrity**: Validate content hasn't changed

## Best Practices

### For Journalists

1. **Witness Immediately**: Attest content as soon as captured
2. **Detailed Notes**: Include location, time, source details
3. **Batch Processing**: Use multi-witness for photo series
4. **Regular Verification**: Periodically verify key content
5. **Public Disclosure**: Share attestation details when publishing

### For Researchers

1. **Pre-Registration**: Witness study protocols before data collection
2. **Milestone Recording**: Attest key research milestones
3. **Data Integrity**: Witness raw data before analysis
4. **Result Protection**: Attest findings before publication
5. **Collaboration Proof**: Document multi-author contributions

### For Organizations

1. **Policy Witnessing**: Attest all policy versions
2. **Compliance Records**: Witness compliance documentation
3. **Audit Trails**: Create comprehensive audit trails
4. **Version Control**: Attest all document versions
5. **Legal Protection**: Witness sensitive communications

### For Content Creators

1. **Original Work**: Attest work before public release
2. **Series Protection**: Use multi-witness for collections
3. **Version History**: Attest each significant version
4. **Collaboration**: Attest collaborative work stages
5. **Distribution**: Include attestation in content metadata

## Security & Privacy

### What's Protected
- Content integrity (via hash)
- Timestamp authenticity
- Attestation immutability
- Verification transparency

### What's Private
- Original content (only hash stored)
- Content details (unless shared in notes)
- Guardian identity (public on blockchain)

### Security Features
- Cryptographic hashing (SHA-256)
- Blockchain immutability
- Transparent verification
- Guardian-only note updates
- Tamper-proof records

## Cost Structure

- Default attestation: 0.5 STX per witness
- Multi-witness: Cost per attestation
- Price adjustable by authority
- Fees support system sustainability

## Technical Specifications

- **Blockchain**: Stacks (Bitcoin Layer 2)
- **Smart Contract**: Clarity language
- **Hash Algorithm**: SHA-256 (32 bytes)
- **Note Limit**: 256 ASCII characters
- **Batch Limit**: 10 attestations per transaction
- **Timestamp**: Block-level precision

## Comparison with Other Solutions

### vs. Traditional Timestamps
- **TruthMark**: Decentralized, immutable, verifiable
- **Traditional**: Centralized, alterable, trust-based

### vs. Notary Services
- **TruthMark**: Instant, global, transparent
- **Notary**: Slow, location-bound, opaque

### vs. IPFS
- **TruthMark**: Timestamp focus, lightweight
- **IPFS**: Storage focus, distributed files

## Integration Guide

### For News Organizations

```clarity
;; Automatic witnessing on publish
(define-public (publish-article (article-hash (buff 32)) (metadata (string-ascii 256)))
  (begin
    (try! (contract-call? .truthmark witness-content article-hash metadata))
    ;; Continue with publication
    (ok true)
  )
)
```

### For Research Platforms

```clarity
;; Witness study results
(define-public (register-study-results (results-hash (buff 32)))
  (contract-call? .truthmark witness-content 
    results-hash 
    "Clinical Trial Results - Study XYZ - Phase 3")
)
```

### For CMS Integration

Integrate TruthMark into content management systems:
1. Generate hash on content save
2. Call witness-content automatically
3. Store attestation ID with content
4. Display verification badge
5. Enable public verification

## Roadmap

- [ ] Multi-party attestation (collaborative witnessing)
- [ ] Attestation expiration/renewal
- [ ] Enhanced search and discovery
- [ ] Mobile application
- [ ] Browser extension
- [ ] CMS plugins (WordPress, Drupal, etc.)
- [ ] API for third-party integration
- [ ] Decentralized storage integration
- [ ] Cross-chain attestation bridges

## Legal Considerations

TruthMark provides technical proof of content integrity. While strong evidence, legal interpretation varies by jurisdiction. Consult legal counsel for:

- Evidence admissibility
- Copyright protection
- Defamation defense
- Regulatory compliance
- International usage

## Community & Support

### Resources
- Documentation: docs.truthmark.io
- Developer Guide: dev.truthmark.io
- API Reference: api.truthmark.io
- Blog: blog.truthmark.io

### Community
- Discord: [Coming Soon]
- Twitter: @TruthMarkChain
- GitHub: github.com/truthmark
- Forum: forum.truthmark.io

### Support
- Email: support@truthmark.io
- FAQ: truthmark.io/faq
- Tutorials: truthmark.io/learn
- Issues: github.com/truthmark/issues
