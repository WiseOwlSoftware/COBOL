      *>--- conformance-case
      *> id: e85-rel-open-of-open-file
      *> rules: [1985-GR-VIII.4.4.4-19]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.4.4 GR19: "If the execution of the OPEN statement
      *> is unsuccessful, the physical file is not affected", then the
      *> I-O status is set and the USE procedure executed. L is open
      *> INPUT; the OPEN OUTPUT ends with 41 (§1985:VIII.1.3.4). The
      *> USE procedure closes the file and reads its record back. An
      *> OPEN that creates the file anew before it fails leaves none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A25.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "E85A25.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  L.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L.
       D1-P.
           DISPLAY "OPEN AFTER OPEN " ST.
           CLOSE L.
           MOVE SPACES TO R.
           OPEN INPUT L.
           READ L AT END DISPLAY "L IS EMPTY".
           DISPLAY "RECORD " R.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT L.
           MOVE "ABCD" TO R.
           WRITE R.
           CLOSE L.
           OPEN INPUT L.
           OPEN OUTPUT L.
           DISPLAY "L OPENED AGAIN".
           STOP RUN.
