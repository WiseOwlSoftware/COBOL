      *>--- conformance-case
      *> id: pb600-rewrite-record-of-no-file-control
      *> rules: [2014-SR-14.9.33.2-1, 1985-SR-VII.4.5.3-2,
      *>    2002-SR-14.8.33.2-2, SR-14.9.35.3-1]
      *> accept: {from: 85}
      *> requires: [A.3-35]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb600-rewrite-record-of-no-file:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1031GPB600RW-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RWF ASSIGN TO "w1031gpb600.dat".
       DATA DIVISION.
       FILE SECTION.
       FD RWF.
       01 RWF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO DONE.
           REWRITE RWF-REC.
       DONE.
           DISPLAY "DONE".
           STOP RUN.
