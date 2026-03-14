
A blockchain-based system designed to bring transparency and accountability to the academic journal peer review process. This smart contract maintains an immutable record of manuscript submissions, reviewer assignments, review submissions, editorial decisions, and publication records.

## Problem Statement

The traditional academic peer review process suffers from:
- Lack of transparency in reviewer selection and evaluation
- No permanent record of review contributions
- Potential for bias without accountability
- Difficulty tracking reviewer performance over time
- Limited visibility into editorial decision-making processes

## Solution

This Clarity smart contract provides:
- Immutable ledger of all peer review activities
- Transparent manuscript submission and tracking
- Verifiable reviewer assignments and credentials
- Permanent record of review submissions with timestamps
- Editorial decision tracking with justifications
- Reviewer reputation scoring based on contribution history
- Public verification of review process integrity

## Core Features

### Manuscript Management
- Submit manuscripts with metadata (title, abstract, keywords, authors)
- Track manuscript status throughout review pipeline
- Record submission timestamps and version history
- Maintain author information and affiliations

### Reviewer System
- Register reviewers with credentials and expertise areas
- Assign reviewers to manuscripts based on expertise
- Track reviewer workload and availability
- Calculate reviewer reputation scores
- Record reviewer response times and quality metrics

### Review Process
- Submit detailed reviews with ratings and comments
- Track review submission timestamps
- Link reviews to specific manuscript versions
- Maintain confidentiality while ensuring transparency
- Record recommendation types (accept, revise, reject)

### Editorial Decisions
- Record editorial decisions with justifications
- Track decision-making timeline
- Link decisions to reviewer recommendations
- Maintain revision request history
- Document final publication decisions

### Publication Records
- Register published manuscripts with DOIs
- Link publications to original submissions
- Track citation information
- Maintain publication metadata

### Analytics & Reporting
- Calculate reviewer performance metrics
- Generate manuscript processing statistics
- Track editorial decision patterns
- Monitor review turnaround times

## Smart Contract Functions

### Manuscript Operations
- `submit-manuscript`: Register new manuscript submission
- `get-manuscript-details`: Retrieve manuscript information
- `update-manuscript-status`: Change manuscript state
- `get-manuscripts-by-author`: List author submissions
- `get-manuscript-count`: Total submissions in system

### Reviewer Operations
- `register-reviewer`: Add new reviewer to system
- `assign-reviewer-to-manuscript`: Create review assignment
- `get-reviewer-info`: Retrieve reviewer credentials
- `get-reviewer-assignments`: List reviewer workload
- `update-reviewer-reputation`: Adjust reputation score
- `calculate-reviewer-metrics`: Compute performance stats

### Review Operations
- `submit-review`: Record review submission
- `get-review-details`: Retrieve review information
- `get-reviews-for-manuscript`: List all manuscript reviews
- `get-reviewer-review-history`: Track reviewer contributions

### Editorial Operations
- `record-editorial-decision`: Log editorial decision
- `get-editorial-decision`: Retrieve decision details
- `update-decision-status`: Modify decision state
- `get-decision-history`: Track decision timeline

### Publication Operations
- `register-publication`: Record published manuscript
- `get-publication-details`: Retrieve publication info
- `link-manuscript-to-publication`: Connect submission to publication

### Query & Analytics
- `get-manuscripts-by-status`: Filter by review stage
- `get-pending-reviews`: List outstanding assignments
- `calculate-average-review-time`: Compute processing metrics
- `get-reviewer-acceptance-rate`: Track reviewer responsiveness

## Data Structures

### Manuscript
- ID, title, abstract, keywords
- Authors list, submission date
- Status, current version
- Assigned reviewers
- Review scores

### Reviewer
- Principal address, name, credentials
- Expertise areas, institution
- Total reviews completed
- Reputation score
- Active assignments

### Review
- Manuscript ID, reviewer ID
- Submission timestamp
- Rating scores, comments hash
- Recommendation type
- Confidentiality flag

### Editorial Decision
- Manuscript ID, decision type
- Decision date, justification hash
- Editor principal
- Final status

### Publication
- Manuscript ID, DOI
- Publication date, journal
- Volume, issue, pages
- Citation count

## Usage

### For Authors
Submit manuscripts and track their progress through the review pipeline with complete visibility into processing times and decision outcomes.

### For Reviewers
Maintain verifiable record of peer review contributions, build reputation scores, and demonstrate expertise in specific academic domains.

### For Editors
Make transparent editorial decisions with accountability, manage reviewer assignments efficiently, and track journal performance metrics.

### For Institutions
Verify researcher contributions to peer review process, validate publication records, and assess academic impact transparently.

## Security & Privacy

- Author and reviewer principals verified on blockchain
- Review comments stored as hashes to maintain confidentiality
- Decision justifications recorded but detailed feedback protected
- Only authorized principals can modify records
- Immutable audit trail of all activities

## Technical Requirements

- Clarity smart contract language
- Stacks blockchain
- Clarinet development environment

## Installation

```bash
# Clone the project
git clone <repository-url>

# Navigate to project directory
cd academic-peer-review-ledger

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Testing

The contract includes comprehensive test coverage for:
- Manuscript submission and tracking
- Reviewer registration and assignment
- Review submission workflows
- Editorial decision recording
- Publication registration
- Query and analytics functions

## Future Enhancements

- Integration with ORCID for author/reviewer identification
- Automated reviewer matching algorithms
- Multi-signature editorial decisions
- Token rewards for quality reviews
- Cross-journal review sharing
- Real-time notification system

## License

MIT License

## Contact

For questions or contributions, please open an issue on the project repository.
