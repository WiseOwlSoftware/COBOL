      *>--- conformance-case
      *> id: sign-of-a-group-with-a-comp-item-85
      *> rules: [1985-SR-VI.5.12.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: sign-and-usage-of-a-group-and-its-items-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.12.3 SR2: "The numeric data description entries
      *> to which the SIGN clause applies must be described,
      *> implicitly or explicitly, as USAGE IS DISPLAY." The SIGN
      *> clause of the group K applies to "each numeric data
      *> description entry subordinate to the group" (GR1), so to K1,
      *> which is COMP. Both entries are on the marked line, since
      *> either can be named. Fails if a compiler checks only the
      *> usage of the entry that has the SIGN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607SGF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  K SIGN IS LEADING. 05 K1 PIC S9(3) COMP.
           05  K2 PIC S9(3).
       01  L USAGE DISPLAY. 05 L1 PIC S9(3) SIGN IS LEADING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
