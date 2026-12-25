      *>--- conformance-case
      *> id: rewrite-not-invalid-key-relative-seq-access
      *> rules: [2002-SR-14.8.33.2-3, 2014-SR-14.9.33.2-2,
      *>    SR-14.9.35.3-2, 1985-SR-VIII.4.6.3-3]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: rewrite-invalid-key-relative-seq-access-control
      *>---
      *> The leg of §2002:14.8.33.2 SR3, §2014:14.9.33.2 SR2,
      *> §2023:14.9.35.3 SR2, §1985:VIII.4.6.3 SR3: the NOT INVALID KEY
      *> phrase, a relative file in sequential access mode.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNKR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwikr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R INVALID KEY CONTINUE END-WRITE.
           CLOSE F.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
<<         REWRITE R NOT INVALID KEY CONTINUE END-REWRITE.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
