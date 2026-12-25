      *>--- conformance-case
      *> id: 1985-GR-VII_4_3_4-26-use-85
      *> rules: [1985-GR-VII.4.3.4-26, 1985-GR-VII.1.3.5-L2.3,
      *>     1985-GR-VII.4.3.4-1, 1985-GR-VII.2.3.4-2]
      *> accept: [85]
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR26: "A value is placed in the I-O status
      *> associated with file-name to indicate the condition"
      *> §1985:VII.4.3.4 GR26: "Any applicable USE AFTER EXCEPTION
      *> procedure is executed"
      *> An unsuccessful OPEN places the I-O status first and then
      *> executes the applicable USE procedure: the status 35 is
      *> already in place when the USE procedure of F1 displays it.
      *> Sibling of the withdrawn 1985-GR-VII_4_3_4-26 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8OPENU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C8F1.DAT"
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "C8F2.DAT"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "XX".
       01  ST2 PIC XX VALUE "XX".
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F1-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       F1-ERR-PARA.
           DISPLAY "USE F1 " ST1.
           STOP RUN.
       F2-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       F2-ERR-PARA.
           DISPLAY "USE F2 " ST2.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "XX" TO ST1.
           OPEN EXTEND F1.
           DISPLAY "AFTER OPEN EXTEND F1 " ST1.
           MOVE "XX" TO ST1.
           OPEN INPUT F1.
           DISPLAY "AFTER OPEN INPUT F1 " ST1.
           OPEN OUTPUT F2.
           MOVE "AAAA" TO R2.
           WRITE R2.
           MOVE "BBBB" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN INPUT F2.
           MOVE "XX" TO ST2.
           OPEN OUTPUT F2.
           DISPLAY "AFTER OPEN OUTPUT F2 " ST2.
           CLOSE F2.
           OPEN INPUT F2.
           PERFORM READ-F2 UNTIL EOF-SW = "Y".
           CLOSE F2.
           STOP RUN.
       READ-F2.
           READ F2
               AT END MOVE "Y" TO EOF-SW
           END-READ.
           IF EOF-SW = "Y"
               DISPLAY "F2 AT END"
           ELSE
               DISPLAY "F2 RECORD " R2.
