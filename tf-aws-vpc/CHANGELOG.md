# Changelog

All notable changes to this module should be documented in this file.

The format is based on Keep a Changelog, and this module is intended to follow Semantic Versioning.

## Unreleased

### Added
- Initial changelog scaffold.
- `web_subnet_cidrs` and `web_subnet_tags`: optional private subnets for the web tier, routed through the private route tables. Outputs `web_subnet_ids` and `web_subnet_ids_list`. Nothing changes when the input is empty.

### Changed
- No user-facing changes recorded yet.

### Fixed
- None.

### Breaking Changes
- None.

## Versioning Guidance

- Use tags such as `v1.0.0`, `v1.1.0`, and `v2.0.0` at the module repository reference level.
- Record breaking changes clearly and bump the major version when compatibility is not preserved.
- Prefer including upgrade notes when inputs, outputs, defaults, or behavior change.