      *>--- conformance-case
      *> id: e85-critical-status-runs-use
      *> rules: [1985-GR-VIII.1.3.4-p3, 1985-GR-VII.1.3.5-p3,
      *>     1985-GR-IX.1.3.4-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.1.3.4 p3, the same words in §1985:VII.1.3.5 p3 and
      *> §1985:IX.1.3.4 p3: the critical error conditions are "any that
      *> begin with the digit 3 or 4"; for them "the implementor
      *> determines what action is taken after the execution of any
      *> applicable USE AFTER STANDARD EXCEPTION procedure". So the USE
      *> procedure of the file runs first, whatever the implementor
      *> does then. OPEN INPUT of a sequential, a relative and an
      *> indexed file that are not present gives 35, and CLOSE of a
      *> relative file that is not open gives 42. Each USE procedure
      *> shows the status and goes on to the next statement; the last
      *> one ends the run, so the implementor's action decides nothing.
      *> A compiler that ends the run at a critical status without the
      *> USE procedure loses the lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85K04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "E85K04S.DAT"
               FILE STATUS IS ST1.
           SELECT L ASSIGN TO "E85K04L.DAT"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS ST2.
           SELECT X ASSIGN TO "E85K04X.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS X-K
               FILE STATUS IS ST3.
           SELECT M ASSIGN TO "E85K04M.DAT"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS ST4.
       DATA DIVISION.
       FILE SECTION.
       FD  S.
       01  S-R PIC X(4).
       FD  L.
       01  L-R PIC X(4).
       FD  X.
       01  X-R.
           05 X-K PIC X(4).
       FD  M.
       01  M-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  ST4 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       D1-P.
           DISPLAY "USE SEQUENTIAL " ST1.
           OPEN INPUT L.
           DISPLAY "L OPENED".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON L.
       D2-P.
           DISPLAY "USE RELATIVE " ST2.
           OPEN INPUT X.
           DISPLAY "X OPENED".
           STOP RUN.
       D3 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON X.
       D3-P.
           DISPLAY "USE INDEXED " ST3.
           CLOSE M.
           DISPLAY "M CLOSED".
           STOP RUN.
       D4 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON M.
       D4-P.
           DISPLAY "USE RELATIVE " ST4.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT S.
           DISPLAY "S OPENED".
           STOP RUN.
