# Sigma — Current Working & Connection Status

## Component

- **Name:** Sigma
- **Description:** Sovereign baseline substrate for the SigmaOS ecosystem
- **Manifest:** `COMPONENT.toml`
- **Agent rules:** `AGENTS.md` (master fleet guidelines — every repo inherits these)

## Working status

- Implementation: Rust workspace (`cli/`, `packages/`, `config/`), real working code — no stubs.
- Verification gates: `cargo fmt --check`, `cargo clippy -- -D warnings`, `cargo test`.
- Test evidence: `cargo test --offline`: 104+ passed; CLI builds cleanly.

## Contract

- Provides:  `substrate_core`
- Depends on:  (none)
- Interconnect hook: `tools-sigmaos.sh`

## Connection status

- Tier-0 substrate repo: the baseline runtime/CLI layer the rest of the fleet builds on.
- Part of the SigmaOS multi-repository component ecosystem; single `main` branch.
- Cross-component wiring is declared in `COMPONENT.toml` ([contract] provides/depends_on) and exercised through `tools-sigmaos.sh`.
- Gaps and next milestones are tracked in `COMPONENT.toml` ([maturity]) and the project wiki.

## AI agent rules for future development

See `AGENTS.md` — it is the authoritative rule set (build/test gates, no-unsafe, AAA tests,
GPL-3.0-or-later, SigmaOS identity, no upstream references, fail-fast, secure defaults).

<!-- sigmaos-whats-next:begin -->

## What's next

- **Declared maturity:** `Implemented`
- **Next milestone:** Desktop environment integration with Hyprland/Quickshell
- **Test evidence:** cargo test --offline: 104+ passed; CLI builds cleanly
- Declared next milestone: Desktop environment integration with Hyprland/Quickshell
- Agent entry points: `AGENTS.md` (rules), `STATUS.md` (current state + fleet connections), `COMPONENT.toml` (contract), `wiki/` (full docs).

<!-- sigmaos-whats-next:end -->
