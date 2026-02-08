# Step 8: Output to User

Display the final summary:

```
================================================================
ANALYSIS COMPLETE
================================================================

Project: {name} ({language}/{framework}, {projectType})
Session: {sessionId}
Files analyzed: 59
Questions: 590 generated, 340 investigated
Findings: 102 total

  Critical: 2
  High:     15
  Medium:   45
  Low:      30
  Info:     10

Top critical/high findings:
  1. [CRITICAL] Security: SQL injection in UserController.php:45
  2. [HIGH] Missing transaction in OrderService.php:67
  3. [HIGH] Race condition in concurrent booking (ReservationService.php:120)
  ...

Reports: .reflect/sessions/{sessionId}/reports/
Summary: .reflect/sessions/{sessionId}/reports/summary.md

Run /reflect-fix --session {sessionId} to fix issues
```

---

**Analysis pipeline complete.**
