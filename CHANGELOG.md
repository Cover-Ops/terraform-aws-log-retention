# Changelog

Semantic versions. Every release lists its sandbox test result.

## 0.1.0 (2026-11-18)
- First release: Every log group with no retention gets one (30 days by default), now and as new ones appear. Retention someone already set is never changed.
- Sandbox test: **passed 2026-11-18** (AWS ap-south-1: apply, re-plan with no changes, destroy, nothing left).
