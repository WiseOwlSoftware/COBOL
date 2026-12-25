      *>--- conformance-case
      *> id: start-without-invalid-key-indexed-85
      *> rules: [1985-SR-IX.4.7.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: start-without-invalid-key-indexed-85-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.7.3 SR3. No USE AFTER STANDARD EXCEPTION procedure
      *> applies to the file and the marked START has no INVALID KEY
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STNOINVI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STNOINVI.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  IX-REC.
           05 IX-KEY PIC X(4).
           05 IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           MOVE "AAAA" TO IX-KEY
<<         START F1 KEY IS = IX-KEY
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
