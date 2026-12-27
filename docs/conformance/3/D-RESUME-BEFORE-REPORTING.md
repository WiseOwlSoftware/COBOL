- **D-RESUME-BEFORE-REPORTING — a RESUME in a USE BEFORE REPORTING declarative ends the GENERATE or the implicit TERMINATE that
  performed it, at COBOL-2002, COBOL-2014 and COBOL-2023; nothing after the declarative is performed (§2002:14.8.31.3 GR2, GR3,
  §2002:14.8.45.3 GR9)**: the declarative is "implicitly performed on each occasion that the named report group is
  processed" (§2002:14.8.45.3 GR9, §2014:14.9.45.3 GR9, §2023:14.9.49.4 GR9), so the GENERATE or TERMINATE is the statement executing
  when control went to it. At COBOL-2002, RESUME AT NEXT STATEMENT transfers control to "an implicit CONTINUE statement that
  immediately follows the end of the statement that was executing when control was transferred to the declarative"
  (§2002:14.8.31.3 GR2), and RESUME AT procedure-name is "as if a GO TO procedure-name-1 were executed" (GR3); a TERMINATE of several
  reports resumes "at the next implicit TERMINATE statement, if any" (§2002:14.8.42.3 GR4).
  **COBOL-2014 and COBOL-2023, an implementor reading.** GR2 there places the implicit CONTINUE in two cases only: a) "When an
  exception condition caused an exception processing procedure to be executed" (§2023:14.9.33.4 GR2a; "When an exception condition
  caused a declarative to be executed", §2014:14.9.31.3 GR2a) and b) a
  declarative "executed instead by a PERFORM statement in the nondeclarative portion" (§2023:14.9.33.4 GR2b; §2014:14.9.31.3 GR2b). A
  report declarative is neither, so no rule of those editions places it. The clause's own summary still transfers control "to the
  statement following the statement that caused a declarative to be executed" (§2014:14.9.31; §2023:14.9.33.1 "to the statement
  following the statement that caused a declarative or an imperative-statement"), GR3 is unchanged (§2014:14.9.31.3 GR3,
  §2023:14.9.33.4 GR3), and TERMINATE's rule still presumes the behaviour (§2014:14.9.42.3 GR4, §2023:14.9.46.4 GR4). **WiseOwl COBOL
  keeps the COBOL-2002 behaviour at all three editions**, with no edition gate.
  **What the abandoned statement leaves.** The declarative runs before the group's page fit and LINE clauses (§2002:14.8.45.3 GR9c,
  GR9d), so the group is not produced and LINE-COUNTER does not move for it. Everything the statement did before the declarative
  stands (an earlier group printed, sum counters added). Nothing after it is performed: a control break's priors are not adopted
  (the next GENERATE senses the break again), GROUP INDICATE is not consumed, and an abandoned TERMINATE leaves the report active.
  The control data items the statement swapped for their priors (§2002:13.16.15.3 GR4a, §2002:14.8.42.3 GR3a) get their own values
  back, so after the statement the program sees what it stored. The engine raises the RESUME as `RaiseResumeSignal` from
  `ReportGroupPresentation.RunBeforeReporting`, and the statement's activation-site catch lands it (`EcCheckingEmitter.EmitActivationSite`).
  <!-- maintainers: Tests: `conformance:cases/14.8.31@2002-RESUME-STATEMENT/pb7601_resume_next_before_reporting`, its `_method` twin and
  `pb7601_resume_at_before_reporting`; `conformance:cases/14.8.42@2002-TERMINATE-STATEMENT/pb7601_terminate_series_resume`;
  `conformance:wiseowl/cases/14.9.33-RESUME/pb7601_resume_before_reporting_2014_2023`;
  `conformance:wiseowl/cases/14.8.31@2002-RESUME-STATEMENT/pb7601_resume_control_footing_restores` and
  `pb7601_resume_page_footing_mid_advance` (a page footing's declarative resuming inside a detail's page advance). -->
