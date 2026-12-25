      *>--- conformance-case
      *> id: pb600-rewrite-record-of-no-file
      *> rules: [2014-SR-14.9.33.2-1, 1985-SR-VII.4.5.3-2,
      *>    2002-SR-14.8.33.2-2, SR-14.9.35.3-1]
      *> requires: [A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb600-rewrite-record-of-no-file-control
      *>---
      *> The leg of §1985:VII.4.5.3 SR2, §2002:14.8.33.2 SR2,
      *> §2014:14.9.33.2 SR1, §2023:14.9.35.3 SR1: a record of the
      *> working-storage section. No REWRITE statement is executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1031GPB600RW.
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
<<         REWRITE WS-REC.
       DONE.
           DISPLAY "DONE".
           STOP RUN.
