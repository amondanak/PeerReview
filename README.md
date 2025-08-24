# PeerReview

**PeerReview** is a decentralized smart contract for managing academic peer review processes with transparent voting on the Stacks blockchain. This contract enables secure, transparent, and tamper-proof peer review and publication decisions.

## 🎯 Features

- **Paper Submission**: Authors can submit papers for peer review with designated reviewers
- **Reviewer Registration**: Anyone can register as a reviewer with reputation tracking
- **Secure Voting**: Only authorized reviewers can vote on specific papers
- **Vote Options**: Support for Accept, Reject, and Needs Revision votes
- **Automatic Finalization**: Paper status determined by majority vote after deadline
- **Reputation System**: Track reviewer statistics and reputation scores
- **Deadline Management**: Time-bound voting periods with automatic closure
- **Transparent Results**: Public access to voting results and paper status

## 🏗️ Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.5
- **Version**: 1.0.0
- **Epoch**: 2.5

### Vote Options
- `VOTE_ACCEPT` (1): Accept the paper
- `VOTE_REJECT` (2): Reject the paper  
- `VOTE_REVISE` (3): Request revisions

### Paper Status
- `STATUS_UNDER_REVIEW` (1): Currently being reviewed
- `STATUS_ACCEPTED` (2): Accepted for publication
- `STATUS_REJECTED` (3): Rejected
- `STATUS_NEEDS_REVISION` (4): Requires revisions

## 🚀 Installation

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) CLI tool
- [Node.js](https://nodejs.org/) (v16 or higher)

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd PeerReview
```

2. Navigate to the contract directory:
```bash
cd PeerReview_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## 💡 Usage Examples

### Submit a Paper for Review
```clarity
;; Submit a paper with title and list of reviewers
(contract-call? .PeerReview submit-paper 
    "Machine Learning in Academic Publishing" 
    (list 'SP1ABC... 'SP2DEF... 'SP3GHI...) 
    u1000) ;; 1000 blocks voting duration
```

### Register as a Reviewer
```clarity
;; Anyone can register as a reviewer
(contract-call? .PeerReview register-reviewer)
```

### Vote on a Paper
```clarity
;; Vote on paper ID 1 (only authorized reviewers)
(contract-call? .PeerReview vote-on-paper u1 u1) ;; Accept vote
(contract-call? .PeerReview vote-on-paper u1 u2) ;; Reject vote
(contract-call? .PeerReview vote-on-paper u1 u3) ;; Needs revision vote
```

### Finalize Paper Status
```clarity
;; Finalize paper after voting deadline (anyone can call)
(contract-call? .PeerReview finalize-paper u1)
```

### Query Paper Information
```clarity
;; Get paper details
(contract-call? .PeerReview get-paper u1)

;; Get voting summary
(contract-call? .PeerReview get-voting-summary u1)

;; Check if voting is still open
(contract-call? .PeerReview is-voting-open u1)
```

## 📋 Contract Functions

### Public Functions

#### `submit-paper`
Submit a new paper for peer review.
- **Parameters**: 
  - `title` (string-ascii 200): Paper title
  - `reviewer-list` (list 10 principal): List of authorized reviewers
  - `voting-duration` (uint): Duration in blocks for voting period
- **Returns**: Paper ID (uint)

#### `register-reviewer`
Register as a reviewer with initial reputation score of 100.
- **Parameters**: None
- **Returns**: Success (bool)

#### `vote-on-paper`
Vote on a specific paper (only authorized reviewers).
- **Parameters**:
  - `paper-id` (uint): ID of the paper
  - `vote` (uint): Vote option (1=Accept, 2=Reject, 3=Revise)
- **Returns**: Success (bool)
- **Requirements**: Must be authorized reviewer, voting still open, hasn't voted before

#### `finalize-paper`
Finalize paper status based on majority vote after deadline.
- **Parameters**: 
  - `paper-id` (uint): ID of the paper
- **Returns**: Final status (uint)
- **Requirements**: Voting deadline passed, paper still under review

### Read-Only Functions

#### `get-paper`
Get complete paper information including vote counts and status.

#### `get-reviewer-info` 
Get reviewer statistics including papers reviewed and reputation score.

#### `is-authorized-reviewer`
Check if an address is authorized to review a specific paper.

#### `get-reviewer-vote`
Get the vote cast by a specific reviewer for a paper.

#### `get-next-paper-id`
Get the next paper ID to be assigned.

#### `is-voting-open`
Check if voting is still open for a paper.

#### `get-voting-summary`
Get comprehensive voting results and paper status.

## 🚀 Deployment Guide

### Local Development
1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .PeerReview register-reviewer)
```

### Testnet Deployment
1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## 🔒 Security Notes

### Security Features
- **Authorization Checks**: Only authorized reviewers can vote on specific papers
- **Double Voting Prevention**: Each reviewer can only vote once per paper
- **Deadline Enforcement**: Votes only accepted within the specified timeframe
- **Immutable Records**: All votes and decisions are permanently recorded on blockchain
- **Input Validation**: All vote options and paper IDs are validated

### Security Considerations
- **Reviewer Selection**: Choose reviewers carefully as they have voting authority
- **Voting Deadline**: Set appropriate deadlines to allow sufficient review time
- **Reputation System**: Monitor reviewer reputation scores for quality assurance
- **Finalization**: Anyone can finalize papers after deadline - consider governance implications

### Error Codes
- `ERR_UNAUTHORIZED` (100): Unauthorized access attempt
- `ERR_PAPER_NOT_FOUND` (101): Paper ID does not exist
- `ERR_ALREADY_VOTED` (102): Reviewer has already voted
- `ERR_VOTING_CLOSED` (103): Voting period has ended
- `ERR_INVALID_VOTE` (104): Invalid vote option provided
- `ERR_NOT_REVIEWER` (105): Address not authorized as reviewer
- `ERR_ALREADY_FINALIZED` (106): Paper status already finalized

## 🧪 Testing

Run the test suite:
```bash
npm test
```

The project includes comprehensive tests covering:
- Paper submission workflow
- Reviewer registration and authorization
- Voting mechanisms and validation
- Status finalization logic
- Error handling and edge cases

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run the test suite
6. Submit a pull request

## 📜 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For questions, issues, or contributions, please:
- Open an issue on GitHub
- Review the Clarity documentation
- Check the Stacks blockchain documentation

---

**Built on Stacks** • **Powered by Clarity** • **Secured by Bitcoin**