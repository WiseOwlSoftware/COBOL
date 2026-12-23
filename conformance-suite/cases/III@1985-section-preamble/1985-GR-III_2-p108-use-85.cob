      *>--- conformance-case
      *> id: 1985-GR-III_2-p108-use-85
      *> rules: [1985-GR-III.2-p108]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "A sequential READ statement is attempted
      *> for the first time on an optional input file that is not
      *> present"
      *> §1985:VII.1.3.5: "The preceding READ statement caused an at
      *> end condition"
      *> An optional absent file opens 05 and its first READ ends 10;
      *> a file read to its end answers 10 and the next READ 46, the
      *> critical status shown in the USE procedure.
      *> Sibling of the withdrawn 1985-GR-III_2-p108 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPIATU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FPIATU1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT OPTIONAL F2 ASSIGN TO "FPIATUNOPE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S4 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1 F2.
       D1P.
           IF ST1 = "46"
               DISPLAY "USE " ST1 " AFTER " S4 " " S1 " " S2
               STOP RUN
           END-IF.
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT F1.
           MOVE "AAAA" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F2.
           DISPLAY "OPEN OPTIONAL " ST2.
           READ F2.
           MOVE ST2 TO S4.
           CLOSE F2.
           OPEN INPUT F1.
           READ F1.
           MOVE ST1 TO S1.
           READ F1.
           MOVE ST1 TO S2.
           READ F1.
           DISPLAY "UNREACHED".
           STOP RUN.
