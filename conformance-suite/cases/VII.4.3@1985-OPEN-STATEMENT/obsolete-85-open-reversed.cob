      *>--- conformance-case
      *> id: obsolete-85-open-reversed
      *> rules: [1985-GR-VII.4.3.1-p1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-open-reversed-control
      *> requires: [open-reversed-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.1 p1: "The REVERSED phrase is an obsolete
      *> element in Standard COBOL". No control reaches the statement,
      *> so no file is needed.
      *> §1985:I.1.5.2.3: "A conforming implementation of Standard
      *> COBOL must provide a warning mechanism, which optionally may
      *> be invoked by the user". The program is legal, runs, and has
      *> the element at the marked line alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "OBSF1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         OPEN INPUT F1 REVERSED.
