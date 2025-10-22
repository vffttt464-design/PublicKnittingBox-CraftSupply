# PublicKnittingBox-CraftSupply

Community yarn and needle sharing stations with pattern libraries, project tracking, and textile arts promotion.

## Overview

PublicKnittingBox-CraftSupply is a decentralized platform designed to facilitate community-driven fiber arts initiatives. This system enables the management of public knitting boxes—shared craft supply stations where community members can access yarn, needles, and notions while sharing patterns and coordinating textile arts activities.

## Vision

Our vision is to create accessible, community-managed craft supply stations that:
- Reduce waste through yarn destashing and donation
- Promote fiber arts education and skill-sharing
- Build stronger communities around textile crafts
- Track and reward contributions to public craft resources
- Provide free access to patterns and project inspiration

## Smart Contracts

The system consists of four interconnected smart contracts, each handling a specific aspect of the public knitting box ecosystem:

### 1. Supply Station Registry
**Contract:** `supply-station-registry.clar`

Tracks and manages the physical inventory of craft supplies at each public knitting box location.

**Key Features:**
- Yarn inventory management (weight, color, fiber type)
- Needle size availability tracking
- Notion and accessory cataloging
- Storage condition monitoring
- Location-based station registry
- Real-time availability updates

### 2. Material Donation Tracker
**Contract:** `material-donation-tracker.clar`

Manages donations of yarn and craft supplies to the community stations.

**Key Features:**
- Donation logging and attribution
- Destash contribution tracking
- Fiber type variety coordination
- Donor history and impact tracking
- Quality and condition verification
- Contribution volume metrics

### 3. Pattern & Project Library
**Contract:** `pattern-project-library.clar`

Maintains a shared repository of knitting and crochet patterns, along with community project tracking.

**Key Features:**
- Free pattern sharing and storage
- Project progress tracking
- Community project coordination
- Skill-level categorization
- Workshop and event scheduling
- Pattern ratings and feedback

### 4. Fiber Arts Rewards
**Contract:** `fiber-arts-rewards.clar`

Implements a token-based incentive system to encourage participation and contributions.

**Key Features:**
- Token rewards for yarn donors
- Pattern contributor recognition
- Knitting circle organizer incentives
- Achievement milestones
- Community engagement tracking
- Redemption options for craft supplies

## Technology Stack

- **Blockchain Platform:** Stacks (Bitcoin L2)
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Version Control:** Git/GitHub

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Git installed
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/vffttt464-design/PublicKnittingBox-CraftSupply.git

# Navigate to project directory
cd PublicKnittingBox-CraftSupply

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Check specific contract
clarinet check contracts/supply-station-registry.clar
```

## Project Structure

```
PublicKnittingBox-CraftSupply/
├── contracts/
│   ├── supply-station-registry.clar
│   ├── material-donation-tracker.clar
│   ├── pattern-project-library.clar
│   └── fiber-arts-rewards.clar
├── tests/
│   └── [test files]
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Use Cases

### For Yarn Donors
- Donate excess yarn from personal stash
- Earn reward tokens for contributions
- Track donation impact on community
- Receive recognition for generosity

### For Crafters
- Access free yarn and supplies
- Browse and download patterns
- Share completed projects
- Join local knitting circles

### For Pattern Creators
- Share original designs with community
- Receive attribution and rewards
- Build reputation as designer
- Contribute to open-source craft library

### For Community Organizers
- Coordinate knitting box locations
- Schedule workshops and events
- Manage supply distribution
- Track community engagement

## Contributing

We welcome contributions from the community! Whether you're a developer, designer, or fiber arts enthusiast, there are many ways to get involved:

1. Submit bug reports or feature requests
2. Contribute code improvements
3. Share pattern designs
4. Help document the system
5. Organize local knitting boxes

## Development Workflow

1. **Main Branch:** Contains stable releases and project documentation
2. **Development Branch:** Active development of new features and contracts
3. **Pull Requests:** All changes reviewed before merging to main

## Security Considerations

- All smart contracts undergo thorough testing
- Donation tracking ensures transparency
- Supply inventory prevents fraud
- Token rewards implement fair distribution

## Roadmap

- **Phase 1:** Core contract deployment (Current)
- **Phase 2:** Web interface development
- **Phase 3:** Mobile app integration
- **Phase 4:** Cross-city coordination features
- **Phase 5:** International expansion support

## Community Guidelines

- Donate clean, usable yarn and supplies
- Share patterns with proper attribution
- Respect storage condition requirements
- Participate in good faith
- Support fellow crafters

## License

This project is open source and available under the MIT License.

## Contact & Support

- **GitHub Issues:** Report bugs or request features
- **Discussions:** Community forum for questions and ideas
- **Documentation:** Comprehensive guides in `/docs`

## Acknowledgments

Special thanks to the fiber arts community for inspiration and to all contributors who help make public craft resources accessible to everyone.

---

**Built with ❤️ for the global fiber arts community**
