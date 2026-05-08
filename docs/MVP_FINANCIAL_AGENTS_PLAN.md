# Progress Group MVP Plan

**Realistic, Complication-Free Multi-Agent System**

## Executive Summary

This plan strips away architectural complexity and focuses on one proven path
to a working MVP in **8 weeks** (not 6 — the extra 2 weeks are for compliance
validation, which you cannot skip in financial services).

**Core Principle:** Start with Paperclip as your backbone, add one agent at a
time, validate each before moving forward. No parallel development tracks that
create integration hell.

---

## Week-by-Week Breakdown

### Phase 1: Foundation (Weeks 1–2)

| Day   | Task                                                             | Deliverable                                                                                  | Owner        |
| ----- | ---------------------------------------------------------------- | -------------------------------------------------------------------------------------------- | ------------ |
| 1–2   | Deploy Paperclip self-hosted (Docker)                            | Running instance with HTTPS                                                                  | DevOps       |
| 3     | Create Progress Group as parent company + 1 sub-company (pilot)  | Org structure in Paperclip                                                                   | Admin        |
| 4     | Define **2 agents only**: Scheduling + CRM                       | Agent profiles with roles, budgets, no approval gates yet                                    | Admin        |
| 5     | Set monthly token budgets ($50/agent for pilot)                  | Budget policies active                                                                       | Admin        |
| 6–7   | Build Scheduling Worker (Python/Node)                            | Service that receives Paperclip heartbeat, calls Claude API, writes back calendar event      | Backend      |
| 8–9   | Build CRM Worker                                                 | Service that syncs contacts, logs interactions                                               | Backend      |
| 10    | OAuth integration: Google Calendar + HubSpot (or simple CRM)     | Connected services, test data flowing                                                        | Backend      |
| 11–12 | End-to-end test: Paperclip heartbeat → Worker → Claude → Calendar/CRM entry | Working pipeline                                                                | QA           |
| 13–14 | **Checkpoint Review** — If Scheduling + CRM work, proceed. If not, fix here. | Go/No-go decision                                                              | Stakeholders |

**Why only 2 agents first?** These are the lowest-risk, highest-volume tasks.
They prove your pipeline works before you add compliance-heavy agents like
Communication or Documents.

**Budget for Phase 1:** ~$200 (API calls + hosting)

---

### Phase 2: Governance Layer (Weeks 3–4)

| Day   | Task                                                                | Deliverable                                              |
| ----- | ------------------------------------------------------------------- | -------------------------------------------------------- |
| 15–16 | Enable audit logging in Paperclip — immutable, append-only          | All actions logged with timestamp, agent ID, action type |
| 17–18 | Add human approval gate for any external-facing action (email, document send) | Approval queue in Paperclip                    |
| 19–20 | Build Review Queue UI (simple web page)                             | List pending approvals, Approve/Reject buttons           |
| 21–22 | Add Agent 3: Communication (email drafting)                         | Worker with approval gate before send                    |
| 23–24 | Integrate Gmail/Outlook OAuth                                       | Email send capability                                    |
| 25–26 | Test approval flow: Agent drafts → Human reviews → Approved → Sent  | Full cycle validated                                     |
| 27–28 | **Checkpoint Review**                                               | Go/No-go                                                 |

**Critical addition:** Before adding Communication, you **must** have audit +
approval working. In financial services, sending an unapproved email is a
compliance violation.

---

### Phase 3: Document & Reporting (Weeks 5–6)

| Day   | Task                                                                                  | Deliverable                                |
| ----- | ------------------------------------------------------------------------------------- | ------------------------------------------ |
| 29–30 | Add Agent 4: Documents (follow-up tracking)                                           | Worker that monitors document status       |
| 31–32 | Implement Day 3/7/14 escalation logic                                                 | Heartbeat routine for aging documents      |
| 33–34 | Add Agent 5: Reporting (weekly/monthly summaries)                                     | Cron job that generates reports            |
| 35–36 | Build simple dashboard — Activity feed + KPIs (token usage, task count, pending approvals) | Executive view v1                     |
| 37–38 | Test escalation: Create document → Wait 3 days → Verify reminder → Wait 7 days → Verify escalation | Automated follow-up working   |
| 39–40 | **Checkpoint Review**                                                                 | Go/No-go                                   |

**Dashboard scope:** Keep it minimal. One page with:

- Pending approvals count (big number)
- Recent activity feed (last 20 actions)
- Token usage this month (progress bar vs budget)

---

### Phase 4: Marketing & Compliance (Weeks 7–8)

| Day   | Task                                                                            | Deliverable                                                  |
| ----- | ------------------------------------------------------------------------------- | ------------------------------------------------------------ |
| 41–42 | Add Marketing Agent with compliance review queue                                | Marketing drafts → Compliance review → Approval → Publish    |
| 43–44 | Implement brand voice prompts (from your agency-agents library or custom)       | Consistent tone across all agent outputs                     |
| 45–46 | Security review: Encrypt all tokens at-rest, rotate OAuth tokens, validate scopes | Security checklist complete                                |
| 47–48 | Compliance validation: Export audit log, verify immutability, test approval chain | Compliance sign-off                                        |
| 49–50 | UAT with pilot users (2–3 internal staff)                                       | Feedback collected, bugs fixed                               |
| 51–52 | **Soft launch** — All 5 agents active, dashboard live, monitoring in place      | MVP live                                                     |

---

## Architecture: The Simple Version

```
┌─────────────────────────────────────┐
│  PAPERCLIP (your command center)    │
│  - Org chart                        │
│  - Agent budgets & roles            │
│  - Approval queues                  │
│  - Audit log (immutable)            │
│  - Heartbeats & routines            │
└──────────────┬──────────────────────┘
               │ HTTP / Webhook
       ┌───────┼───────┐
       ▼       ▼       ▼
   ┌───────┐ ┌───────┐ ┌───────┐
   │Worker │ │Worker │ │Worker │
   │Sched  │ │ CRM   │ │ Comm  │
   │(Python)│(Python)│(Python)│
   └───┬───┘ └───┬───┘ └───┬───┘
       │         │         │
       ▼         ▼         ▼
    Google    HubSpot    Gmail/
   Calendar    /CRM      Outlook
```

**No Layer 4 custom dashboard in MVP.** Use Paperclip's native UI for
operations, build the "Mission Control" dashboard in Phase 2 post-MVP. This
saves 2 weeks and eliminates a potential failure point.

---

## Technology Stack (Locked)

| Layer        | Tool                                              | Why                                              |
| ------------ | ------------------------------------------------- | ------------------------------------------------ |
| Orchestrator | Paperclip (self-hosted)                           | Proven, open-source, has everything you need     |
| Workers      | Python 3.11 + FastAPI                             | Simple, async, huge ecosystem                    |
| LLM          | Claude API (Sonnet for most, Haiku for simple tasks) | Best reasoning for financial tasks            |
| Database     | Paperclip's built-in + PostgreSQL if needed       | Don't add complexity                             |
| Cache        | None in MVP                                       | Add Redis only if you hit performance issues     |
| Hosting      | VPS (Hetzner/DigitalOcean) or AWS EC2             | $20–50/month                                     |
| Monitoring   | Paperclip logs + simple alerting                  | No Prometheus/Grafana yet                        |

**What you DON'T need in MVP:**

- Kubernetes
- Microservices (5 workers in one repo is fine)
- Custom message queue (use Paperclip's webhooks)
- Vector database (RAG comes later)
- Multiple LLM providers (stick with Claude)

---

## Risk Mitigation: What Kills MVPs & How to Avoid It

| Risk                            | Probability      | Mitigation                                                    |
| ------------------------------- | ---------------- | ------------------------------------------------------------- |
| OAuth token expiration          | High             | Auto-refresh logic in Week 2, not Week 6                      |
| Claude API rate limits          | Medium           | Implement retry with exponential backoff from Day 1           |
| Context window overflow         | Medium           | Keep prompts under 4k tokens, summarize conversation history  |
| Approval bottleneck             | Medium           | Set SLA alerts: if approval pending > 4 hours, notify manager |
| Budget overruns                 | Medium           | Hard stop at 100% budget, no exceptions                       |
| Paperclip breaking changes      | Low              | Pin to specific version, test upgrades in staging             |
| Compliance audit failure        | High (if skipped) | Build audit trail FIRST, not last                            |

---

## Budget Estimate (8 Weeks)

| Item                                  | Cost           |
| ------------------------------------- | -------------- |
| VPS hosting                           | $100           |
| Claude API (5 agents, light usage)    | $800–1,200     |
| Paperclip                             | $0 (self-hosted)|
| Domain + SSL                          | $50            |
| **Total**                             | **~$1,000–1,400** |

---

## Success Criteria (MVP is "Done" When)

- [ ] 5 agents defined in Paperclip with roles and budgets
- [ ] Scheduling + CRM workers handling real tasks without errors (1 week stable)
- [ ] Communication worker with human approval before any email send
- [ ] Document follow-up with Day 3/7/14 escalation working automatically
- [ ] Weekly report generated and emailed to executives
- [ ] Audit log exports complete decision trail for any action
- [ ] Dashboard shows pending approvals, recent activity, token usage
- [ ] 2-week UAT with internal users, zero critical bugs

---

## Post-MVP Roadmap (Don't Build This Yet)

| Phase | Timeline      | Focus                                                                                          |
| ----- | ------------- | ---------------------------------------------------------------------------------------------- |
| 2     | Months 3–4    | Custom "Mission Control" dashboard, multi-entity (6 service lines), marketing automation with compliance |
| 3     | Months 5–6    | White-labeling for partners, advanced analytics, RAG for document processing                   |
| 4     | Months 7–12   | Distribution partnerships, Phase 2 features from RFP                                           |

---

## Immediate Next Steps (This Week)

1. **Confirm Paperclip license** — Is it MIT? Apache? This affects your "no vendor lock-in" claim.
2. **Set up VPS + Docker** — Get Paperclip running locally by Friday.
3. **Create one test agent** — Scheduling, no worker yet, just the Paperclip profile.
4. **Get Claude API key** — Start testing prompts for calendar scheduling.

---

**The golden rule:** If a feature doesn't directly enable one of the 5 agents
to do its core job, it doesn't go in the MVP. The "premium black + gold
dashboard" is beautiful but it can wait 8 weeks. A working approval gate
cannot.
