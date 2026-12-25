      *>--- conformance-case
      *> id: obsolete-2002-padding-character
      *> rules: [2002-GR-12.3.4.10-p1, 2002-DOC-B.3-9]
      *> accept: [2002]
      *> flag: {kind: obsolete, at: [2002]}
      *> control: obsolete-2002-padding-character-control
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10 p1: "The PADDING CHARACTER clause is an
      *> obsolete element in this International Standard".
      *> §2002:4.2.12: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "OBSF1"
<<         PADDING CHARACTER IS "*".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
