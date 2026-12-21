# Security Policy

## Supported Versions

SigmaOS is a rolling-release project. Security fixes land on `main` and are
published through the rolling package repositories; there are no long-term
support branches.

## Reporting a Vulnerability

Please do **not** open a public issue for security reports.

- Email: aaryan.singh.chauhan.09@gmail.com
- Subject line: `SECURITY ISSUE`
- Include: affected component/repo, version or commit, reproduction steps,
  and impact assessment.

You can expect an acknowledgement within a few days. Please give us a
reasonable window to ship a fix before public disclosure.

## Scope

This policy covers the SigmaOS component repositories under
[github.com/AaryanSinghChauhan09](https://github.com/AaryanSinghChauhan09),
including the ISO images and package repositories published from them.

## Security Tooling

- `SigmaOS-security-audit` — cross-repo security scanner (secrets, CVEs,
  hardening checks).
- Fleet security guidance lives in `docs/SECURITY.md` and each repo's
  `AGENTS.md` / `COMPONENT.toml`.
