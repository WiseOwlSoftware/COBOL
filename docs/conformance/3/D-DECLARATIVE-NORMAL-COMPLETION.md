- **D-DECLARATIVE-NORMAL-COMPLETION — Normal completion of a declarative — "a fatal exception occurs within the scope of the declarative" (§2023:14.6.13.1.2 GR1,
  spec silent on three points)**: **the condition is COBOL-2023's.** The rule makes a declarative that falls off its end "not complete normally" when a
  fatal exception occurs within its scope; COBOL-2002 and COBOL-2014 list statements only ("An EXIT FUNCTION, EXIT METHOD, EXIT
  PROGRAM, GOBACK, RESUME, or STOP statement that is specified in this function, method, or program is executed within the
  scope of the declarative", §2002:14.5.12.1.1 GR1, §2014:14.6.12.1.1 GR1), so a declarative of theirs that handled a fatal
  condition (an ON SIZE ERROR phrase, a CALLed program's own declarative) and ran to its end completed normally. Each
  declarative is judged by the edition of its own element. **Choices: at COBOL-2023 (a) "occurs" is read as "is RAISED"** — checking for it is
  enabled (§2023:14.6.13.1.1: with checking off nothing is set to exist, so nothing occurs); **(b) the scope is DYNAMIC and
  run-unit wide** — a fatal raised in a procedure the declarative PERFORMs or a program it CALLs is within it, and the
  mark reaches every open declarative; at every edition **(c) an executed RESUME marks the open
  declaratives of ITS OWN program instance only** ("specified in this … program"): one that §2023:14.9.33.4 GR1 made a CONTINUE,
  and one that ended another declarative run during this one. The disposition after a declarative falls
  off its end is by FATALITY, not by how it completed, wherever a rule does not key on normal completion (§2023:14.9.49.4
  GR13, GR7 b)/c), GR12 b)/c)), so only a USE procedure invoked while a format 1 SORT is active (§2023:14.9.40.4 GR17) and the MERGE (§2023:14.9.24.4 GR7, GR12) implicit transfers tell a not-normal fall-off from a normal one; a CALL, an explicit
  input-output statement and a RAISE go on (nonfatal) or end the run unit (fatal) alike after both. For example, when the implicit OPEN of a MERGE's GIVING file fails, a declarative that completes normally bypasses that file, and the MERGE is terminated after one that executed a RESUME, that fell off its end after another declarative of the program executed a RESUME within it, or that performed a procedure whose RESUME §2023:14.9.33.4 GR1 made a CONTINUE. **(d) A Format 4 (EXCEPTION OBJECT) declarative's not-normal fall-off is
  treated as normal**: §2023:14.6.13.1.5 names only the normal case ("completes normally, execution continues as specified
  in the activating statement for normal execution"). <!-- maintainers: Witnesses `conformance:cases/14.6.13.1.2-Normal-completion-of-a-declarative-procedure/pb8080_declarative_completion_sort`
  and `pb8080_declarative_completion_merge` (COBOL-2002, COBOL-2014 and COBOL-2023, whose answers differ), `conformance:cases/14.6.13.1.2-Normal-completion-of-a-declarative-procedure/pb1122_declarative_fatal_in_scope_merge`
  (COBOL-2002; a MERGE GIVING file whose implicit OPEN fails: a declarative that completes normally BYPASSES the file, one that
  RESUMEs, fell off after another declarative of the program RESUMEd within it, or PERFORMed a procedure whose RESUME
  §2023:14.9.33.4 GR1 made a CONTINUE TERMINATES the MERGE) and `unit:DeclarativeActivationRecordTests`. -->

