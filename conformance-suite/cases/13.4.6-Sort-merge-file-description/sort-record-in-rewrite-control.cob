      *>--- conformance-case
      *> id: sort-record-in-rewrite-control
      *> rules: [SR-13.4.6.3-4, 2014-SR-13.4.5.2-4,
      *>    2002-SR-13.3.5.2-4]
      *> accept: {from: 2002}
      *> requires: [A.3-35]
      *> source-format: fixed
      *>---
      *> The control of sort-record-in-rewrite:
      *> the sort record follows the word FROM of the same statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420SRRK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420srrf.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S ASSIGN TO "m420srrs.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       SD  S.
       01  S-ONE PIC X(4).
       01  S-TWO PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
       NEVER-P.
           REWRITE F-REC FROM S-TWO.
