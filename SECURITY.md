# Security policy

## Supported versions

Security updates are provided for the latest version on the default branch.

## Report a vulnerability

Do not open a public issue for a vulnerability or include real tokens, VINs, coordinates, addresses, or server URLs in a report. Use GitHub’s private vulnerability reporting feature for this repository. If it is unavailable, open a minimal public issue asking a maintainer to enable a private reporting channel without disclosing technical details.

Include the affected version, reproducible impact, and a redacted proof of concept. Allow maintainers reasonable time to investigate before public disclosure.

## Deployment responsibilities

Treat every backend credential as a sensitive location-tracking credential. Tessalytics Backend public mode combines bearer authentication with required HTTPS, host validation, no-store responses, and rate limiting; a VPN or additional proxy login is optional defense in depth. Its explicitly enabled public-HTTP compatibility mode is not confidential and must be treated as insecure. TeslaMateApi is different: its built-in `API_TOKEN` does not protect all read-only endpoints, so protect it with a VPN or authenticated HTTPS reverse proxy. Never expose PostgreSQL, MQTT, or an unauthenticated API instance.

The app only reads and holds no Tesla account credential. Versions before 2.0 could store an Owner API refresh token, which can unlock and start a car. 2.0 deletes it on first launch, but only from the Keychain group it was saved in: a build signed with another team or bundle identifier cannot see it. Disconnect Owner API in the old version before switching to such a build.

Tessalytics never disables TLS validation and does not provide a trust-any-certificate option.
