# Main branch verification

Reviewed commit: `611a563ff605fb6ce8f5c958fe5f6f8e7df43680`.

TaskBudgetTracker in src/adb/task-budget.ts uses inclusive expiration for independent action-count and elapsed-time bounds. Both boundaries and pre-bound behavior matched 2,304 direct calls into the TypeScript implementation in Node 24. The strict > boundary mutant is distinguished. Model assumes nonnegative integer elapsed time and an unchanging configuration, not wall-clock monotonicity or the correctness of higher-level callers. Live ADB was not exercised.

Reproduce the formal checks with Lean 4.35.0:

```sh
lean docs/verification/MainAudit.lean
```

This records selected properties and is not a proof of the complete repository. No production behavior was changed.
