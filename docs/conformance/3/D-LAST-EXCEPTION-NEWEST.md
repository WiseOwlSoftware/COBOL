- **D-LAST-EXCEPTION-NEWEST — EXCEPTION-STATUS names the newest condition, also inside a declarative or WHEN phrase.** This
  entry speaks for COBOL-2002, COBOL-2014 and COBOL-2023. When a second exception condition is raised while the declarative or the WHEN phrase
  of a first one runs, FUNCTION EXCEPTION-STATUS returns the name of the second. `§2023:14.6.13.1.1` can be read as fixing the first
  for the length of the phrase, but it also defines the last exception status as "the last level-3 exception condition that was
  raised in the run unit" and sets it at every raise, and the function returns the name "associated with the last exception status"
  (`§2023:15.33.3 RV1`). No rule saves or restores that status around a declarative, and EXCEPTION-LOCATION, EXCEPTION-STATEMENT and
  EXCEPTION-FILE are defined on the same status, so they describe the condition EXCEPTION-STATUS names. The condition that
  caused the phrase to run still decides what follows it: its fatality, and where RESUME goes. GnuCOBOL 3.2.0 returns the
  newest name.
