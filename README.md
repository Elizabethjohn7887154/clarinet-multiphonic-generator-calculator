# Clarinet Multiphonic Generator Calculator

A revolutionary computational tool for calculating and generating clarinet multiphonic fingerings based on desired pitches and timbral characteristics.

## Overview

This smart contract system provides computational tools for acoustic modeling and compositional integration, enabling systematic exploration of the clarinet multiphonic universe. It revolutionizes contemporary composition by expanding sonic possibilities and providing composers with scientifically-validated fingerings.

## Features

### Acoustic Calculation and Prediction
- Calculates theoretical multiphonics from physical modeling of clarinet bore and tone holes
- Predicts stability and volume of each component pitch within multiphonics
- Generates fingering combinations most likely to produce desired pitch combinations
- Analyzes thousands of possible fingerings, ranking by acoustic stability and ease of production
- Validates predictions against database of known multiphonics from performance literature

### Compositional Integration Tools
- Allows composers to search for multiphonics by constituent pitches or timbral qualities
- Generates musical examples showing multiphonics in compositional contexts with voice leading
- Exports fingering charts and notation for discovered multiphonics in standard formats
- Synthesizes audio approximations helping composers preview multiphonics without performer access
- Maintains crowdsourced database where performers add newly discovered multiphonics

## Smart Contracts

### 1. acoustic-calculation-and-prediction
Handles all acoustic modeling, physical calculations, and multiphonic predictions based on clarinet acoustics.

### 2. compositional-integration-tools
Provides composer-facing tools for searching, generating, and exporting multiphonic information.

## Technology Stack

- **Clarity Smart Contracts**: Blockchain-based immutable storage and computation
- **Clarinet**: Development and testing framework
- **Vitest**: JavaScript testing framework

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm

### Installation

```bash
npm install
```

### Testing

```bash
npm test
```

### Validation

```bash
clarinet check
```

## Usage

This system enables:
1. **Composers**: Find and preview multiphonics for their compositions
2. **Performers**: Contribute newly discovered multiphonics to the database
3. **Researchers**: Access validated acoustic data for multiphonic analysis

## Development

Contracts are written in Clarity and stored in the `/contracts` directory. Tests are in the `/tests` directory.

## License

MIT

## Contributing

Contributions welcome! This is an evolving system for expanding clarinet performance techniques.
