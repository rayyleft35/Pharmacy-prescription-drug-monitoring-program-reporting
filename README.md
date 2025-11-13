# Pharmacy Prescription Drug Monitoring Program (PDMP) Reporting

## Overview

A blockchain-based controlled substance platform that submits dispensing data, queries patient histories, supports clinical decision-making, and prevents prescription abuse through secure and compliant prescription drug monitoring.

## Description

This smart contract system provides pharmacies with an automated solution for submitting controlled substance dispensing data to state Prescription Drug Monitoring Programs (PDMPs) while enabling authorized healthcare providers to query patient prescription histories. The platform ensures regulatory compliance, prevents doctor shopping, identifies at-risk patients, and supports safe prescribing practices.

## Core Features

### Dispensing Data Submission
- **Automated Reporting**: Submit controlled substance dispensations to PDMP database
- **Comprehensive Data**: Capture patient, prescriber, medication, and quantity details
- **Schedule Tracking**: Monitor DEA schedule classifications (II, III, IV, V)
- **Batch Submissions**: Efficient bulk reporting for high-volume pharmacies
- **Compliance Verification**: Ensure all required data elements are included

### Patient History Queries
- **Prescription Lookup**: Search patient dispensing history across all pharmacies
- **Date Range Filtering**: Query specific timeframes for clinical assessment
- **Multi-State Support**: Access interstate prescription data where available
- **Risk Indicators**: Flag potential abuse patterns and concerning behaviors
- **Real-Time Access**: Immediate availability for point-of-care decisions

### Clinical Decision Support
- **Morphine Milligram Equivalent (MME) Calculation**: Track daily opioid dosage
- **Concurrent Prescriptions**: Identify overlapping controlled substance prescriptions
- **Multiple Prescriber Alert**: Flag patients seeing multiple providers
- **Early Refill Detection**: Identify premature prescription refills
- **Benzodiazepine/Opioid Combinations**: Alert to dangerous drug combinations

### Abuse Prevention
- **Doctor Shopping Detection**: Identify patients obtaining prescriptions from multiple providers
- **Pharmacy Shopping**: Flag patients filling prescriptions at multiple pharmacies
- **Dosage Escalation Tracking**: Monitor increasing opioid doses over time
- **Lost/Stolen Reports**: Document and track lost or stolen prescription claims
- **Diversion Indicators**: Identify patterns suggesting prescription diversion

## Contract: pdmp-reporting-coordinator

This contract manages the complete PDMP reporting lifecycle, from pharmacy dispensing submissions through provider queries and abuse pattern detection.

### Key Functions

- **submit-dispensing**: Report controlled substance dispensation to PDMP
- **query-patient-history**: Retrieve patient prescription history
- **calculate-mme**: Compute morphine milligram equivalents
- **flag-concern**: Document potential abuse or diversion concerns
- **authorize-provider**: Grant healthcare provider query access
- **get-dispensing-report**: Retrieve specific dispensing record
- **check-overlapping-prescriptions**: Identify concurrent controlled substances
- **get-risk-score**: Calculate patient abuse risk score

## Technical Architecture

### Data Structures

**Dispensing Reports Map**
- Report ID and pharmacy identifier
- Patient demographics
- Prescriber information (DEA number, NPI)
- Medication details (NDC, name, strength)
- Quantity dispensed and days supply
- Fill date and refills remaining
- DEA schedule classification

**Patient History Index**
- Patient-to-dispensing cross-reference
- Chronological prescription records
- MME calculations and tracking
- Risk indicators and flags

**Provider Authorization**
- Authorized healthcare providers
- Query access levels
- Specialty and practice information
- Access audit trail

### Access Control

- **Pharmacies**: Submit dispensing reports
- **Healthcare Providers**: Query patient histories
- **Regulatory Agencies**: Oversight and compliance monitoring
- **Law Enforcement**: Authorized investigations (with proper credentials)

## Benefits

### For Pharmacies
- **Streamlined Reporting**: Automated PDMP submission reduces manual effort
- **Regulatory Compliance**: Ensure state and federal reporting requirements
- **Clinical Support**: Access patient histories for dispensing decisions
- **Liability Protection**: Documented due diligence for controlled substances

### For Healthcare Providers
- **Informed Prescribing**: Complete patient prescription history at point of care
- **Risk Assessment**: Identify patients at risk for addiction or overdose
- **Care Coordination**: Ensure safe prescribing across multiple providers
- **Guideline Adherence**: Support CDC opioid prescribing guidelines

### For Patients
- **Safety Protection**: Prevent dangerous drug interactions and overdoses
- **Coordinated Care**: Ensure all providers have complete medication information
- **Abuse Prevention**: Early intervention for substance use disorders
- **Privacy Compliance**: HIPAA-compliant data handling

### For Public Health
- **Epidemic Monitoring**: Track opioid epidemic trends and patterns
- **Intervention Targeting**: Identify high-risk areas for prevention programs
- **Diversion Prevention**: Detect and prevent prescription drug diversion
- **Data Analytics**: Support evidence-based policy decisions

## Use Cases

1. **Pharmacy Dispensing**: Real-time PDMP submission when filling controlled substances
2. **Provider Prescribing**: Check patient history before writing opioid prescriptions
3. **Emergency Department**: Assess patient risk before prescribing controlled substances
4. **Pain Management**: Monitor chronic opioid therapy patients
5. **Substance Use Treatment**: Identify patients needing addiction services
6. **Regulatory Audits**: Verify pharmacy compliance with reporting requirements
7. **Law Enforcement**: Investigate prescription fraud and diversion

## Getting Started

### Prerequisites
- Clarinet installed for Clarity smart contract development
- Understanding of pharmacy operations and PDMP requirements
- Knowledge of DEA schedules and controlled substances
- Familiarity with HIPAA and privacy regulations

### Installation

```bash
# Clone the repository
git clone https://github.com/rayyleft35/Pharmacy-prescription-drug-monitoring-program-reporting.git

# Navigate to project directory
cd Pharmacy-prescription-drug-monitoring-program-reporting

# Run contract checks
clarinet check

# Run tests
clarinet test
```

### Configuration

1. Register pharmacy locations with DEA and state licenses
2. Authorize healthcare providers with valid credentials
3. Configure automated dispensing system integration
4. Set risk thresholds and alert parameters
5. Establish data retention and privacy policies

## Testing

The contract includes comprehensive tests covering:
- Dispensing report submissions with all required fields
- Patient history queries and data retrieval
- MME calculations for various opioids
- Risk score algorithms and thresholds
- Provider authorization and access control
- Abuse pattern detection logic
- Privacy and security controls
- Edge cases and error handling

Run tests with:
```bash
clarinet test
```

## Security Considerations

- All prescription data encrypted and HIPAA-compliant
- Access control limits queries to authorized providers only
- Patient identifiers protected with privacy safeguards
- Audit trail records all data access and queries
- Compliance with 42 CFR Part 2 (substance use treatment records)
- State-specific PDMP regulations adherence

## Future Enhancements

- Integration with major pharmacy management systems
- Real-time interstate data exchange (PMP InterConnect)
- Machine learning for improved abuse detection
- Automated prescriber alerts for high-risk patients
- Mobile app for provider queries
- Predictive analytics for overdose prevention
- Integration with electronic health records (EHR)
- Naloxone co-prescription recommendations

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit a pull request with detailed description

## License

This project is licensed under the MIT License.

## Support

For questions, issues, or feature requests, please open an issue on GitHub.

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain to provide pharmacies and healthcare providers with secure, compliant, and effective tools for prescription drug monitoring and abuse prevention.
