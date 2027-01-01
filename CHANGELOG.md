# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]
### Added
- `ViaCep::Address` exposes `complement`, `unit`, `state_name`, `region`, `ddd`, and `siafi` from ViaCEP responses.
- `ViaCep::Address#raw_response` provides a read-only snapshot of the full response.

## [2.1.0] - 2027-01-01
### Added
- `ViaCep.find(cep)` looks up one address by CEP without changing the existing `ViaCep::Address.new` API.
- `ViaCep.find_by_address(state:, city:, street:)` returns matching addresses. Both lookup methods accept an optional `timeout:` in seconds.
- Specific errors for invalid input, missing CEPs, HTTP failures, connection failures, timeouts, and invalid service responses. HTTP errors expose their status.

### Changed
N/A

### Deprecated
N/A

### Removed
N/A

### Fixed
N/A

### Security
N/A

## [2.0.3] - 2019-07-20
### Added
- Create CHANGELOG.md file to track changes.

### Fixed
- Improve public API documentation
