      *>--- conformance-case
      *> id: cd-output-second-validation-entry
      *> rules: [2002-SR-A.1.2.2-9]
      *> flag: {kind: syntax, at: [2002]}
      *> control: cd-output-second-validation-entry-ok
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR9, of the records of an output CD entry:
      *> "only the first redefinition may contain VALUE clauses." A
      *> level 88 entry of the validation format has a VALUE clause
      *> (§2002:13.14.1 format 4), and the marked one stands in the
      *> second record. A compiler that looks at the VALUE clauses of
      *> data items and of condition-names only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDVE.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT
           STATUS KEY IS CO-ST.
       01  OUT-1 PIC X(10) VALUE SPACE.
       01  OUT-2.
           02  OUT-2-A PIC X(8).
           02  OUT-2-B PIC X(2).
<<         88  VALUE "00" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
