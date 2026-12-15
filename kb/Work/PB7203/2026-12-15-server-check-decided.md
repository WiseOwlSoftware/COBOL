# PB7203: the server check is decided (the review's B1)

On 2026-12-15, at the computer, the owner was asked again, as they had requested, whether GitHub should enforce the one path. The question explained three choices:

- a required status that only the pipeline can post, using a new GitHub App;
- the same status posted with the existing gh token, which anything holding that token can also post;
- no server check, meaning client-side refusals plus detection after the fact.

The owner answered **"GitHub App (Recommended)"**. This answer supersedes the provisional "No server check" in this note's item 5. Item 5 is now closed.

**What the design does now (DESIGN-pipeline.md 5.1 and 9):**
- The ruleset on `main` requires the status `pipeline/admitted`, with its source pinned to the pipeline's own GitHub App.
- The enqueue module posts the status on the queued head T'.
- The merge-queue watcher posts it on each merge-group commit whose pull requests are all admitted trains.
- `ruleset.py check` refuses a ruleset that lacks the check or names another source.
- Detection stays. A merge without an admitted head is a BYPASS, and it stops the line (5.10).
- The hook and the drift test stay as early warnings.

**Owed by the owner, once, before the switch-over (cutover step 3):** create the GitHub App, with the commit-statuses read-and-write permission and nothing else, and install it on WiseOwlSoftware/COBOL. Its id and key path then go into the new process's configuration. The pipeline gives the owner the exact steps when step 10 begins.

**Cutover step 7:** the check is added to the ruleset only after the new process has posted the status on one queued head, by `ruleset.py apply --owner-go` quoting this decision. The old lanes cannot post it, so adding the check earlier would block them.

**The App was created and installed the same day.** The owner confirmed it through GitHub's manifest flow. The App is "WiseOwl COBOL pipeline" (slug `wiseowl-cobol-pipeline`, id 6236475), and it is installed on WiseOwlSoftware/COBOL only (installation 193344474).

That was checked with the App's own key, which read back:
- the permissions `{metadata: read, statuses: write}`;
- the repositories `['WiseOwlSoftware/COBOL']`.

The configuration and key are in `<coord>/pipeline/github-app/` (`app.json` and `private-key.pem`). Both are readable only by the owner's Windows account.

This host's Python has neither PyJWT nor `cryptography`. The check signed the App's JWT with `openssl dgst -sha256 -sign`, and the enqueue module's signer must make the same choice or add the dependency.
