      *>--- conformance-case
      *> id: start-without-invalid-key-relative-85
      *> rules: [1985-SR-VIII.4.7.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: start-without-invalid-key-relative-85-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.7.3 SR3. No USE AFTER STANDARD EXCEPTION procedure
      *> applies to the file and the marked START has no INVALID KEY
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STNOINVR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STNOINVR.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           MOVE 1 TO RK
<<         START F1 KEY IS = RK
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
