# Step 5: Collect INVESTIGATE Questions

After all screening is complete:

1. Read all `questions/{hash}.json` files from the session directory
2. For each file, collect questions where `screening === "INVESTIGATE"`
3. Build a dispatch list:

```json
[
  {
    "filePath": "src/Controller/UserController.php",
    "hash": "a1b2c3d4e5f6",
    "questionId": "q1",
    "question": "Does the controller sanitize user input before passing to the query?",
    "dimension": "security",
    "context": "$this->repository->findByEmail($request->get('email'))"
  }
]
```

4. For resumed sessions: filter out questions that already have analysis files on disk (`analyses/{hash}-{qid}.json` exists)

Display collection summary:
```
INVESTIGATE questions collected: 340 across 59 files
Already analyzed (skipped): 0
Remaining to analyze: 340
```

---

**Step 5 complete.** Read `steps/step-6-analysis.md` and execute it.
