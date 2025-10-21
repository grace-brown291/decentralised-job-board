# Decentralised Job Board

A revolutionary job board platform built on blockchain technology that eliminates recruitment fees while providing superior matching between employers and candidates. The system features skill verification, anonymous applications, salary transparency, and comprehensive career development tracking.

## 🚀 Vision

Traditional job boards charge excessive fees and provide limited value to both job seekers and employers. Our decentralised approach creates a fairer ecosystem that:

- **Eliminates middleman fees** - Direct connections between employers and candidates
- **Reduces hiring bias** - Anonymous application processes focus on skills and competency
- **Ensures transparency** - Open salary ranges and workplace condition reporting
- **Promotes growth** - AI-driven career development recommendations based on market trends

## 🏗️ Architecture

The platform consists of two core smart contracts:

### 1. Talent Matching Contract (`talent-matching.clar`)

**Core Functions:**
- **Skill-Based Matching**: Advanced algorithms match candidates with opportunities based on verified competencies
- **Anonymous Applications**: Bias-free hiring process that prioritizes skills over demographics
- **Interview Coordination**: Automated scheduling and feedback collection systems
- **Career Development**: Personalized recommendations based on skills gaps and market trends

**Key Features:**
- Competency verification through blockchain-based assessments
- Anonymous candidate profiles with verified skill scores
- Automated matching algorithms considering skills, experience, and preferences
- Interview scheduling with feedback loops for continuous improvement
- Career pathway mapping with recommended skill development

### 2. Workplace Transparency Contract (`workplace-transparency.clar`)

**Core Functions:**
- **Salary Transparency**: Maintains open salary ranges and compensation data
- **Workplace Reporting**: Anonymous feedback from current and former employees
- **Employer Reputation**: Dynamic reputation systems based on employee satisfaction
- **Negotiation Support**: Fair compensation advocacy and market data provision

**Key Features:**
- Anonymous salary reporting with verification mechanisms
- Workplace condition ratings across multiple dimensions
- Employer reputation scores based on retention rates and employee feedback
- Diversity and inclusion metrics with improvement tracking
- Compensation negotiation tools with market benchmarks

## 🔧 Technical Implementation

**Blockchain:** Stacks blockchain using Clarity smart contracts
**Language:** Clarity (.clar files)
**Development Environment:** Clarinet
**Testing:** Comprehensive unit tests for all contract functions

## 🎯 Benefits

### For Job Seekers
- **Zero Platform Fees** - Keep 100% of your negotiated salary
- **Skill-First Matching** - Opportunities based on verified competencies
- **Career Growth** - Personalized development recommendations
- **Fair Compensation** - Transparent salary data and negotiation support
- **Bias Reduction** - Anonymous applications focus on merit

### For Employers
- **Better Matches** - Advanced algorithms find ideal candidates
- **Reduced Hiring Time** - Streamlined interview and feedback processes
- **Transparent Reputation** - Build trust through open workplace reporting
- **Cost Effective** - No recruitment agency fees
- **Diversity Goals** - Tools to improve workplace inclusion

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js for testing environment
- Git for version control

### Development Setup

```bash
# Clone the repository
git clone <repository-url>
cd decentralised-job-board

# Check contract syntax
clarinet check

# Run tests
npm test

# Deploy to testnet
clarinet deploy --testnet
```

## 📋 Smart Contract Overview

### Data Structures
- **Candidate Profiles**: Skills, experience, preferences, anonymised identifiers
- **Job Postings**: Requirements, compensation, company information, matching criteria
- **Skill Assessments**: Blockchain-verified competency scores
- **Workplace Reviews**: Anonymous feedback with reputation impact
- **Salary Data**: Transparent compensation information across roles and regions

### Key Functions
- `register-candidate`: Create anonymous candidate profile with verified skills
- `post-job`: Employers create opportunities with transparent requirements
- `match-candidates`: AI-driven matching based on skills and preferences
- `submit-application`: Anonymous application process with skill verification
- `schedule-interview`: Automated interview coordination
- `submit-review`: Anonymous workplace condition reporting
- `update-reputation`: Dynamic employer reputation based on feedback

## 🔐 Security & Privacy

- **Anonymous Applications**: Candidate identity protected until mutual match
- **Encrypted Data**: Sensitive information secured using blockchain cryptography
- **Verification Systems**: Skills and reviews verified through cryptographic proofs
- **Reputation Integrity**: Multi-factor reputation system prevents gaming

## 🌍 Impact

This decentralised job board addresses critical issues in the current recruitment ecosystem:

1. **Economic Impact**: Eliminates billions in recruitment fees globally
2. **Social Impact**: Reduces hiring bias and promotes workplace diversity
3. **Career Development**: Provides accessible career guidance based on market data
4. **Transparency**: Creates accountability in workplace conditions and compensation
5. **Innovation**: Demonstrates blockchain's potential in employment and HR

## 🤝 Contributing

We welcome contributions from developers, HR professionals, and blockchain enthusiasts. Please see our contribution guidelines for more information.

## 📄 License

This project is open source and available under the MIT License.

---

*Building the future of work through decentralised technology.*