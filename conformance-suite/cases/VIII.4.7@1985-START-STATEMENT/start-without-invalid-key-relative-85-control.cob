      *>--- conformance-case
      *> id: start-without-invalid-key-relative-85-control
      *> rules: [1985-SR-VIII.4.7.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of start-without-invalid-key-relative-85: the INVALID
      *> KEY phrase is specified.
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
           START F1 KEY IS = RK
               INVALID KEY CONTINUE
           END-START
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
