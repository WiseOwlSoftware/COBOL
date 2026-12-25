      *>--- conformance-case
      *> id: pb1283-renames-occurs-operand
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3,
      *>    2002-SR-13.16.43.2-3, 1985-SR-VI.5.11.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1283-renames-occurs-operand-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.45.3 SR3: "Data-name-1 shall not be used as a
      * qualifier. Data-name-1 may be qualified only by the names of the
      * associated level 01, FD, or SD entries. Data-name-1, data-name-2
      * and data-name-3 shall not be subject to any OCCURS clauses."
      * (§2002:13.16.43.2 SR3 forbids data-name-2 and data-name-3 to have
      * or be subordinate to an OCCURS clause.)
      * This leg: data-name-2 A has an OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1283N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X OCCURS 3 VALUE "A".
<<     66 X1 RENAMES A.
       PROCEDURE DIVISION.
       MAIN-P0.
           DISPLAY "DONE"
           STOP RUN.
