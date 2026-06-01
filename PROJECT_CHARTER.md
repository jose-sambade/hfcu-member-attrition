# Project 2 Charter — HFCU Member Attrition with Feature Store & Drift Monitoring

**Repo (to be created).** `hfcu-member-attrition`
**Charter version.** v1.0 — locked
**Charter date.** May 2026
**Course charter this project follows.** Session Zero v3
**Project status.** Selected; not yet started (begins ~week 9 of P1)

---

## 1. Business scenario

Members who disengage from HFCU — declining balances, abandoning direct deposit,
fewer logins, eventual account closure — represent both lost revenue and a
mission failure for a community credit union built on member relationships.
Acquiring a new member costs HFCU roughly five to seven times what it costs to
retain an existing one, and disengaged members rarely respond to broad marketing
campaigns. Retention requires *early* identification.

The VP of Member Experience needs a six-month forward-looking attrition risk
score for every active member, refreshed monthly, that the Marketing and
Member Services teams can act on through targeted retention offers and
relationship-management outreach.

Unlike the fraud project (P1), this is a **batch**, **member-level** prediction
problem with a longer horizon and moderate class imbalance — a fundamentally
different shape of predictive problem despite sitting in the same analytics
family. This project is also where HFCU's analytics function takes its first
serious step toward production MLOps: a feature store, a model registry, and
drift monitoring.

## 2. Stakeholders

| Role | Stake |
|---|---|
| **VP of Member Experience** | Owns retention KPIs; signs off on the model |
| **Director of Marketing** | Operationalizes the score into retention campaigns |
| **Member Services Manager** | Front-line outreach to flagged members |
| **Data / Analytics Lead** | Owns the feature store and model lifecycle going forward |
| **Chief Risk Officer** | (P1 stakeholder) — supplies fraud-experience signal as input |

## 3. Business questions to answer

1. Which active members are most likely to attrit within the next six months?
2. Which behavioral signals are most predictive — and which are leading vs. lagging?
3. How does attrition risk vary by tenure, age band, branch, and product mix?
4. Did P1's fraud experience cause measurable downstream attrition? (Cross-project insight.)
5. How will we know when the model has stopped working — and what triggers retraining?

## 4. Two ways to be wrong (cost asymmetry)

| Error type | What it means | Cost |
|---|---|---|
| **False negative** | Member at real risk scored as safe; no outreach | Lost member, lost lifetime value |
| **False positive** | Loyal member scored as at-risk; receives unnecessary outreach | Marketing cost, possible "creepy" perception |

Cost asymmetry here is gentler than fraud's: false positives are mostly a
marketing-spend nuisance rather than a member-friction event. This shifts the
threshold-tuning conversation in interesting ways during Phase 5.

## 5. Data plan — fully synthetic with a Kaggle reference

### 5.1 Why fully synthetic

Three reasons. First, P2 must demonstrate **controlled** drift across all three
flavors (data, concept, performance) — that requires us to *inject* drift at a
known point in time, which can only be done in synthetic data. Second, the
feature store work requires point-in-time correct joins, which require dated
feature snapshots that public datasets rarely supply at sufficient density.
Third, the cross-project link to P1 requires that ~45,000 of P2's `member_id`
values match P1's exactly, which is impossible with off-the-shelf data.

### 5.2 Kaggle reference (for distributional realism)

Used as a calibration reference, not as the source data. Likely candidate:
**IBM Telco Customer Churn** or **Bank Customer Churn (Shrutimechlearn)**.
Used to inform realistic ranges, correlations, and outcome rates. The choice
between the two is finalized in Phase 2 (Data Understanding).

### 5.3 Synthetic dataset design

~45,000 active members × 24 monthly snapshots = ~1.08M rows. Member IDs
overlap with the first 45,000 of P1's range. Snapshot density supports
point-in-time correct feature retrieval.

| Field | Type | Generation rule |
|---|---|---|
| `member_id` | string | `M-000001`–`M-045000`; aligns with P1 |
| `snapshot_date` | date | Month-end; 24 monthly snapshots |
| `product_count` | integer | 1–6; higher counts correlate with retention |
| `months_since_last_login` | integer | 0–24+; right-skewed; >6 is a strong attrition signal |
| `mobile_app_logins_per_month` | integer | Poisson-distributed; correlates inversely with attrition |
| `avg_monthly_balance` | float | Log-normal, $200–$85,000 |
| `direct_deposit_flag` | bool | 55% True; strong retention predictor |
| `loan_active_flag` | bool | 30% True; correlates with retention |
| `avg_monthly_transaction_count` | integer | Negative-binomial; declining trend signals attrition |
| `tenure_yrs` | integer | 0–30; matches P1's `member_tenure_yrs` |
| `age_band` | category | `18–25`, `26–35`, `36–50`, `51–65`, `65+` |
| `branch_code` | category | `BR-01`–`BR-08`; matches P1 |
| `account_type_mix` | category | Derived: which P1 account types this member holds |
| `had_fraud_event_flag` | bool | **Derived from P1**; ~3% True; mild attrition signal |
| `months_since_last_fraud_event` | integer | Derived from P1; null if no event |
| `attrition_label` | bool | Target; ~15% positive rate over horizon |

### 5.4 Drift injection plan

Three drift events injected into the synthetic timeline at known dates so we
can practice detection:

1. **Data drift (month 13).** Mobile-app login distribution shifts upward portfolio-wide (simulating a successful UX redesign); balance distribution flattens slightly.
2. **Concept drift (month 16).** The relationship between `direct_deposit_flag` and retention weakens — direct deposit was a strong loyalty proxy when paychecks anchored banking relationships; that anchor has loosened.
3. **Performance drift (month 18).** A combination of (1) and (2) plus a new behavior (members increasingly use HFCU as a secondary account) drives observed model accuracy down measurably even though no single feature looks dramatically off.

The dates are documented but the *student* (you) detects them through the
monitoring system, not by reading the docs. That's the point of the exercise.

## 6. Analytics methodology

Member-level binary classification, batch-scored monthly. Methodology is
justified in detail during Phase 4. Headline plan:

- Baseline: logistic regression with class weights.
- Tree models: random forest, XGBoost, LightGBM.
- Class imbalance: class weights; SMOTE only if class weights underperform.
- Feature engineering: lag features (3, 6, 12-month rolling stats) computed via Feast feature views.
- Model registry: MLflow tracking server (local), with a registered "production" version.
- Monitoring: Evidently for data drift; custom metrics for concept and performance drift; thresholds tied to business cost.

## 7. CAP Essentials domain coverage

| Phase | CAP Domain | What this project covers |
|---|---|---|
| 1. Business Understanding | I, II | Reframing classification for a marketing stakeholder; cost asymmetry differs from fraud |
| 2. Data Understanding | III | Synthetic data review, Kaggle reference comparison, snapshot design |
| 3. Data Preparation | III | Feast feature views, point-in-time joins, train/val/test windowing |
| 4. Modeling | IV, V | Why batch classification + lag features; ensemble selection; cross-validation strategy under time-aware splits |
| 5. Evaluation | VI (planning) | Threshold tuning against marketing cost model; first walk-forward evaluation across the 24-month timeline |
| 6. Deployment | VI | AWS + Azure follow-ups; batch scoring pipeline; MLflow registry promotion |
| All phases | **VII — heavy emphasis** | Drift detection, retraining trigger logic, model audit trail |

P2 is where Domain VII (Lifecycle Management) finally gets the depth it
deserves. P1 only stubbed it.

## 8. OSI semantic model deliverable

Project 2 deepens the OSI work introduced in P1. The `/semantic/` folder contains:

- `datasets.yaml` — defines the attrition dataset, the snapshot grain, member entity.
- `metrics.yaml` — `attrition_rate`, `engagement_score`, `tenure_avg`, `direct_deposit_share`, `at_risk_member_count`, etc.
- `dimensions.yaml` — **NEW for P2** — `tenure_bucket`, `age_band`, `branch`, `product_mix`, `member_segment`. Includes simple hierarchies (e.g., branch → region).
- `ai_context.yaml` — **NEW for P2** — synonyms (`attrition` = `churn` = `departure`; `member` = `customer`); instructions for downstream LLM agents (e.g., "when a user asks about 'losing customers,' interpret as `attrition_rate`").

Conformance: OSI v1.0. Validated against the spec schema before each commit.

## 9. New tooling specific to Project 2

| Tool | Role |
|---|---|
| **Feast** (open-source) | Feature store: entities, feature views, online + offline stores, point-in-time correct joins |
| **MLflow** (local) | Experiment tracking and model registry |
| **Evidently** | Data drift detection (input distribution shifts) |
| **Custom drift logic** | Concept drift (input → output relationship shifts) and performance drift (accuracy decay) |
| **Docker Desktop** | Hosts Feast and MLflow services locally |
| **scikit-learn pipelines, XGBoost, LightGBM** | Modeling stack |

Wave 2 of the install plan in Session Zero v3 covers all of these.

## 10. Repository structure

```
hfcu-member-attrition/
├── README.md
├── PROJECT_CHARTER.md                 ← This document
├── problem-framing/
│   └── business_case.md               ← CAP I & II
├── data/
│   ├── data_dictionary.md             ← CAP III
│   ├── synthetic_data_gen.py          ← Generates 24-month timeline + drift events
│   └── drift_injection_log.md         ← Documents WHEN drift was injected (instructor-mode)
├── feature-store/                     ← NEW for P2
│   ├── feast_repo/                    ← Feast feature definitions
│   │   ├── entities.py
│   │   ├── feature_views.py
│   │   └── feature_store.yaml
│   └── README.md
├── notebooks/
│   ├── 01_eda.ipynb
│   ├── 02_feature_engineering.ipynb
│   ├── 03_modeling.ipynb
│   └── 04_walk_forward_evaluation.ipynb
├── drift-monitoring/                  ← NEW for P2
│   ├── data_drift.ipynb               ← Evidently
│   ├── concept_drift.ipynb            ← Custom
│   ├── performance_drift.ipynb        ← Custom
│   └── retraining_trigger.md          ← The decision logic
├── semantic/
│   ├── README.md
│   ├── datasets.yaml
│   ├── metrics.yaml
│   ├── dimensions.yaml                ← NEW for P2
│   └── ai_context.yaml                ← NEW for P2
├── reports/
│   └── findings_summary.md
├── models/
│   ├── model_notes.md
│   └── mlflow/                        ← Local MLflow tracking artifacts (gitignored beyond manifest)
├── deployments/
│   ├── aws/
│   │   ├── deploy.md
│   │   ├── infra/
│   │   └── teardown.md
│   └── azure/
│       ├── deploy.md
│       ├── infra/
│       └── teardown.md
└── depth-prompts/
    └── revisit_prompts.md
```

## 11. Tentative week-by-week schedule

P2 runs ~14–16 weeks because three-flavor drift adds 2–3 weeks over a
data-drift-only scope. Begins at week 9 of P1 (alternating-day schedule per
Session Zero v3 §7).

| Weeks | CRISP-DM Phase | Focus | Newly introduced concepts |
|---|---|---|---|
| 9–10 | (Setup) | Wave 2 tools install, Docker, Feast, MLflow local services | Docker basics, services running locally |
| 11–13 | 1. Business Understanding | Reframing classification for marketing stakeholder; cost model | Cost-of-marketing vs. cost-of-loss tradeoff |
| 14–16 | 2. Data Understanding | Synthetic-generator design, drift events plan, Kaggle reference | Time-aware EDA, snapshot semantics |
| 17–19 | 3. Data Preparation | Feast entities, feature views, point-in-time joins | Feature store discipline |
| 20–22 | 4. Modeling | Walk-forward training, MLflow tracking, ensemble selection | MLflow runs, registry, walk-forward CV |
| 23 | 5. Evaluation | Threshold tuning against marketing cost; baseline metrics | Cost-aware evaluation |
| 24 | 6a. Drift monitoring buildout | Evidently for data drift; custom for concept + performance | The full drift-detection stack |
| 25 | 6b. Retraining trigger logic | When does the system retrain? Manual vs. automatic | Trigger design and audit trail |
| 26 | Project close | Findings, depth-prompts, OSI YAML finalization | Documentation polish |
| Post | Cloud follow-ups (separate sessions) | AWS deploy + teardown · Azure deploy + teardown | SageMaker / Azure ML feature store equivalents |

## 12. Definition of done

- [ ] Business case
- [ ] Data dictionary
- [ ] Synthetic data generator + drift injection log
- [ ] Feast feature repo (entities, feature views, online/offline stores)
- [ ] MLflow tracking with at least one registered "production" model version
- [ ] Four notebooks (EDA, feature engineering, modeling, walk-forward eval)
- [ ] Three drift-monitoring notebooks (data, concept, performance)
- [ ] Retraining trigger logic document
- [ ] Four OSI YAML files (datasets, metrics, dimensions, ai_context) validated against v1.0
- [ ] Findings summary, model notes, README
- [ ] Depth prompts file
- [ ] DATA_INVENTORY.md updated for the new dataset, fields, OSI files, and member-ID overlap with P1

## 13. Open questions deferred to coaching sessions

- What does HFCU actually lose when a member attrits — and is that loss the same for a 3-year member vs. a 15-year member?
- If a feature store is a discipline more than a tool, what does the discipline look like when only one analyst (you) is using it?
- Drift detection tells you the model has degraded. What's the *first* question you should ask before retraining?

---

*Charter authored as part of the HFCU Analytics Portfolio coaching engagement.*
*Project 2 of 5. Begins after Project 1's Phase 4 commences.*
