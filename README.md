# HFCU Member Attrition with Feature Store & Drift Monitoring (Project 2)

**Status:** scaffolded; not yet started.

Project 2 of the [HFCU Analytics Portfolio](https://github.com/jose-sambade/hfcu-analytics-portfolio).
Development of a six-month forward-looking attrition risk
score for every active member, refreshed monthly. 
Includes the first production MLOps components: 
a feature store, a model registry, and drift monitoring.

See [`PROJECT_CHARTER.md`](./PROJECT_CHARTER.md) for the full scope, including:

- Stakeholders (Chief Risk Officer, BSA/AML Officer)
- Cost-asymmetry framing
- CAP Essentials domain coverage
- OSI v1.0 semantic-layer deliverables
- Tentative 14–16 week schedule
- Dual-cloud deployment plan (AWS + Azure, paired with teardown discipline)

## Repository structure

This repo follows the HFCU portfolio convention:
```
hfcu-member-attrition/
├── README.md             ← this file
├── PROJECT_CHARTER.md    ← scope, methodology, schedule
├── problem-framing/      ← business case (CAP Domains I & II)
├── data/                 ← raw, processed, and synthetic enrichment
├── notebooks/            ← EDA, preprocessing, modeling
├── semantic/             ← OSI v1.0 YAML files
├── reports/              ← findings summary (CAP VI)
├── models/               ← model notes (CAP V)
├── feature-store/
├── drift-monitoring/
├── deployments/          ← AWS and Azure follow-up sessions
└── depth-prompts/        ← future-work prompts to revisit this project
```