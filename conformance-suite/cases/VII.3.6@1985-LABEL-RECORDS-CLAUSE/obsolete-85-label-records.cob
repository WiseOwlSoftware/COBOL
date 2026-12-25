      *>--- conformance-case
      *> id: obsolete-85-label-records
      *> rules: [1985-GR-VII.3.6.1-p1, 1985-GR-VIII.3.2.4-4,
      *>    1985-GR-IX.3.2.4-4]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-label-records-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.6.1 p1: "The LABEL RECORDS clause is an obsolete
      *> element in Standard COBOL"; §1985:VIII.3.2.4 GR4 and
      *> §1985:IX.3.2.4 GR4 take the clause over and say it again.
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
<<         LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
