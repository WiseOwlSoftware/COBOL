      *>--- conformance-case
      *> id: two-options-of-one-pair-of-brackets-85
      *> rules: [1985-SR-IV.2.1.4-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: two-options-of-one-pair-of-brackets-85-control
      *> requires: [A.3-33, open-reversed-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:IV.2.1.4: "When brackets, [ ] , enclose a portion of a
      *> general format, one of the options contained within the
      *> brackets may be explicitly specified or that portion of the
      *> general format may be omitted." The format of the OPEN
      *> statement (§1985:VII.4.3.2) stacks REVERSED and WITH NO REWIND
      *> in one pair of brackets after file-name-1. The marked line
      *> writes both.
      *> REVERSED is an obsolete element, so the control marks the same
      *> place.
      *> Fails if the stacked options are read as two optional phrases,
      *> one after the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPREVNR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "oprevnr.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
<<         OPEN INPUT F REVERSED WITH NO REWIND.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
