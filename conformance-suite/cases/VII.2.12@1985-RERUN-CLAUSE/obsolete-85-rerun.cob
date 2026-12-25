      *>--- conformance-case
      *> id: obsolete-85-rerun
      *> rules: [1985-GR-VII.2.12-p1, 1985-GR-VII.2.10.1-p1,
      *>    1985-GR-VIII.2.6.1-p1, 1985-GR-IX.2.8.1-p1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-rerun-control
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12 p1: "The RERUN clause is an obsolete element in
      *> Standard COBOL"; §1985:VII.2.10.1 p1, §1985:VIII.2.6.1 p1 and
      *> §1985:IX.2.8.1 p1 say it of the clause in the I-O-CONTROL
      *> paragraph of each module.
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
           SELECT F2 ASSIGN TO "OBSF2".
       I-O-CONTROL.
<<         RERUN ON F1 EVERY END OF REEL OF F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       FD  F2.
       01  F2-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
