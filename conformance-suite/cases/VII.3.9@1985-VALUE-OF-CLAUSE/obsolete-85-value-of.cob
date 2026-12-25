      *>--- conformance-case
      *> id: obsolete-85-value-of
      *> rules: [1985-GR-VII.3.9.1-p1, 1985-GR-VIII.3.2.4-6,
      *>    1985-GR-IX.3.2.4-6]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-value-of-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.9.1 p1: "The VALUE OF clause is an obsolete
      *> element in Standard COBOL"; §1985:VIII.3.2.4 GR6 and
      *> §1985:IX.3.2.4 GR6 take the clause over and say it again.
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
       FD  F1
<<         VALUE OF SUITE-LABEL-ITEM IS "OBSF1".
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
