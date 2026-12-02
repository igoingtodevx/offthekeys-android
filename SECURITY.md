# Security

Report vulnerabilities privately through [GitHub security advisories](https://github.com/igoingtodevx/offthekeys-android/security/advisories/new). Do not post recordings, text, credentials, backup files or unredacted logs publicly.

The code is derived from Dictate Keyboard 6.4.0. The fork modifies branding and disables the upstream paid cloud provider, including restored wallet credentials, its network endpoint and the Play billing permission; it does not independently replace or audit the entire upstream keyboard, accessibility service or provider stack. Offthekeys does not operate a transcription backend. When using a cloud or custom provider, verify its HTTPS endpoint and data policies. An HTTP self-hosted endpoint is not encrypted in transit. Disable history and review backup settings if you do not want local copies.

For more details, see the upstream [privacy policy at the pinned revision](https://github.com/DevEmperor/DictateKeyboard/blob/f77871bd97b9441b3315a1abe4ce22986937923a/PRIVACY_POLICY.md), which describes the upstream app, not an Offthekeys legal privacy policy. The upstream paid cloud service description is not an Offthekeys service.
