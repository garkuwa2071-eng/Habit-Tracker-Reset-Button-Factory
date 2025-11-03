# Habit Tracker Reset Button Factory

> Industrializes the art of starting over every Monday.

## Overview

The **Habit Tracker Reset Button Factory** is a blockchain-based smart contract system that brings transparency and mathematical rigor to the all-too-familiar cycle of building habits, breaking streaks, and starting over. Built on the Stacks blockchain using Clarity, this project quantifies what we all know too well: the fragility of habit streaks and the disproportionate time spent setting up versus actually doing.

## Concept

This project implements two core smart contracts that model the psychology and behavior patterns of habit tracking:

### 1. Streak Fragility Index
Models how a single missed day can collapse a carefully built 27-day habit run. This contract tracks:
- Streak lengths and their vulnerability coefficients
- The psychological impact of breaking streaks
- Historical patterns of streak breaks
- Recovery time after streak failures

### 2. Motivation to Setup Time Ratio
Quantifies the time spent choosing colors, fonts, and layouts versus actually performing the habits themselves. This contract measures:
- Setup time investments
- Actual habit execution time
- The ratio between planning and doing
- Productivity paradoxes in habit formation

## Features

- **Transparent Tracking**: All data stored immutably on the blockchain
- **Mathematical Modeling**: Quantifies behavioral patterns with precision
- **Historical Analysis**: Track patterns over time to understand your habit cycles
- **No Cross-Contract Dependencies**: Clean, independent contract architecture
- **Simple & Clean**: Focused implementation without unnecessary complexity

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite

## Contract Architecture

The system consists of two independent smart contracts:

```
contracts/
├── streak-fragility-index.clar
└── motivation-to-setup-time-ratio.clar
```

Each contract operates independently with no trait usage or cross-contract calls, ensuring maximum simplicity and reliability.

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Habit-Tracker-Reset-Button-Factory

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Check contract syntax
clarinet check

# Run the Clarinet console
clarinet console
```

## Contract Details

### Streak Fragility Index

This contract models the mathematics of habit streaks:

- **Track Streaks**: Record daily habit completions
- **Calculate Fragility**: Mathematical model of streak vulnerability
- **Break Analysis**: Understand why and when streaks fail
- **Recovery Metrics**: Measure bounce-back time

### Motivation to Setup Time Ratio

This contract quantifies the planning vs. doing paradox:

- **Setup Time Tracking**: Log time spent on configuration
- **Execution Time Tracking**: Log time spent on actual habits
- **Ratio Calculation**: Compute the setup-to-execution ratio
- **Productivity Insights**: Identify when planning becomes procrastination

## Use Cases

1. **Personal Habit Analysis**: Understand your own patterns of habit formation and failure
2. **Behavioral Research**: Aggregate anonymous data for studying habit psychology
3. **Gamification**: Create challenges based on streak fragility scores
4. **Accountability Systems**: Public commitment mechanisms using blockchain permanence

## Testing

Run the test suite:

```bash
npm test
```

Run Clarinet checks:

```bash
clarinet check
```

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

This project is open source and available under the MIT License.

## Acknowledgments

Built with Clarity and inspired by everyone who's ever spent more time color-coding their habit tracker than actually building habits.

---

**Disclaimer**: This is a demonstration project combining blockchain technology with behavioral psychology. While the contracts model real phenomena, they are intended for educational and experimental purposes.
