      *>--- conformance-case
      *> id: obsolete-85-data-records-sort-file
      *> rules: [1985-GR-XI.3.2.4-1]
      *> accept: [85]
      *> flag: {kind: obsolete, at: [85]}
      *> control: obsolete-85-data-records-sort-file-control
      *> source-format: fixed
      *>---
      *> §1985:XI.3.2.4 GR1: in a sort-merge file description entry too
      *> "The DATA RECORDS clause is an obsolete element in Standard
      *> COBOL".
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
       SD  F1
<<         DATA RECORD IS F1-REC.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
