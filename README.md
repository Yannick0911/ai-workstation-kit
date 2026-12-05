# AI Workstation Kit | Reproducible Claude Code & Agentic Dev Environment

![Shell](https://img.shields.io/badge/Shell-Bash%2FZsh-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![Claude Code](https://img.shields.io/badge/Workflow-Claude_Code-D97757?style=flat-square)
![Observability](https://img.shields.io/badge/Observability-ccusage_+_Graphify-0A66C2?style=flat-square)

**AI Workstation Kit** is a portable, tool-agnostic **AI-native engineering workstation setup** centered on Claude Code (CLI & VS Code). It packages the guardrails, rule harnesses, skills, plugin evaluations, and operational runbooks needed to ship production software with AI coding agents reliably.

---

## Architecture

```mermaid
flowchart LR
    DEV["Developer"] --> HARNESS["Rule Harness & Guardrails"]
    HARNESS --> AGENTS["Claude Code + Specialized Skills"]
    AGENTS --> OBS["Observability & Cost Tracking<br/>(ccusage · Graphify)"]
    AGENTS --> SAFE["Security Gates<br/>(Gitleaks · TDD · Diff Review)"]
```

---

## Highlights

- **Structured Runbook**: End-to-end documentation covering installation, context hygiene, session compaction, and sub-agent orchestration.
- **Evaluated Ecosystem**: Evidence-based benchmarks and adoption verdicts for developer tooling (`ccusage`, `Graphify`, `RTK`, `Obsidian`, etc.).
- **Security-First Defaults**: Pre-commit secret scanning and strict boundaries against automated pushes or unreviewed auth/payment edits.

---

## Development Timeline & Metrics

| Metric | Value |
|---|---|
| **Development Window** | Oct 2026 – Dec 2026 |
| **Commit History** | 5 curated commits |
| **Role** | Creator & Maintainer |

---

## Author

Built by **Yannick Sica** | Full-Stack Engineer & AI-Native Solo Builder (Abidjan, Côte d'Ivoire).
