      *>--- conformance-case
      *> id: rewrite-not-invalid-key-sequential-file
      *> rules: [2002-SR-14.8.33.2-3, 2014-SR-14.9.33.2-2,
      *>    SR-14.9.35.3-2]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: rewrite-invalid-key-sequential-file-control
      *>---
      *> The leg of §2002:14.8.33.2 SR3, §2014:14.9.33.2 SR2,
      *> §2023:14.9.35.3 SR2: the NOT INVALID KEY phrase, a file with
      *> sequential organization.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNKS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwiks.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
<<         REWRITE R NOT INVALID KEY CONTINUE END-REWRITE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
