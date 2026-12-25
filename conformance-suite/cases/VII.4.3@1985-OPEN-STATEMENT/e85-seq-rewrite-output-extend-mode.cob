      *>--- conformance-case
      *> id: e85-seq-rewrite-output-extend-mode
      *> rules: [1985-GR-VII.4.3.4-4, 1985-GR-VII.4.5.4-1]
      *> accept: [85]
      *> requires: [A.3-34, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR4, table 2: REWRITE is permitted in the I-O
      *> mode alone. In the output mode (S1) and in the extend mode
      *> (S2) it is unsuccessful. Two I-O statuses apply, 49 (the file
      *> is not open in the I-O mode) and 43 (the last statement for
      *> the file was not a READ), and "If more than one value applies,
      *> the implementor determines which of the applicable values to
      *> place in the I-O status" (§1985:VII.1.3.5): either is accepted
      *> and any other status is shown. Each result is shown in the USE
      *> procedure of its file; that of S1 goes on with S2 and that of
      *> S2 ends the run, so what the implementor does after a critical
      *> status decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "E85A12A.DAT"
               FILE STATUS IS ST1.
           SELECT S2 ASSIGN TO "E85A12B.DAT"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  S1.
       01  R1 PIC X(4).
       FD  S2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON S1.
       D1-P.
           IF ST1 = "43" OR "49"
               DISPLAY "OUTPUT MODE REFUSED"
           ELSE
               DISPLAY "OUTPUT MODE " ST1.
           OPEN EXTEND S2.
           MOVE "NEW2" TO R2.
           REWRITE R2.
           DISPLAY "REWRITTEN IN EXTEND MODE".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON S2.
       D2-P.
           IF ST2 = "43" OR "49"
               DISPLAY "EXTEND MODE REFUSED"
           ELSE
               DISPLAY "EXTEND MODE " ST2.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT S2.
           MOVE "OLD2" TO R2.
           WRITE R2.
           CLOSE S2.
           OPEN OUTPUT S1.
           MOVE "OLD1" TO R1.
           WRITE R1.
           MOVE "NEW1" TO R1.
           REWRITE R1.
           DISPLAY "REWRITTEN IN OUTPUT MODE".
           STOP RUN.
