      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_3_4-26-use-85
      *> rules: [1985-GR-VII.4.3.4-26]
      *> accept: [85]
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
           EXIT PROGRAM.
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
           EXIT PROGRAM.
       READ-F2.
           READ F2
               AT END MOVE "Y" TO EOF-SW
           END-READ.
           IF EOF-SW = "Y"
               DISPLAY "F2 AT END"
           ELSE
               DISPLAY "F2 RECORD " R2.
       END PROGRAM C8OPENU.
      *>--- test
      *> id: pb5200_use_mode_of_open_refused_closed_with_lock_38
      *> rules: [1985-GR-VII.4.3.4-26]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5200 -- an OPEN of a file closed WITH LOCK is unsuccessful with I-O status 38 (§1985:VII.1.3.5
      *> "I-O Status = 38. A permanent error exists because an OPEN statement is attempted on a file previously
      *> closed with lock"), and the OPEN's USE procedures then run (§1985:VII.4.3.4 GR26b: "Any applicable USE
      *> AFTER EXCEPTION procedure is executed"). §1985:VII.4.6.4 GR5 c) and b) make the OUTPUT and INPUT procedures
      *> applicable to a file "in the process of being opened" in that mode, so each refused OPEN runs the procedure
      *> of ITS mode, after the status is set (§1985:VII.4.3.4 GR26a.
      *> DERIVATION -- every expected line follows from the rules, nothing from the compiler:
      *>  - OPEN OUTPUT of an absent file creates it (status 00); WRITE 00; CLOSE WITH LOCK 00.
      *>  - OPEN OUTPUT: status 38, then the OUTPUT procedure: "USE OUTPUT 38", "OPEN OUTPUT 38".
      *>  - OPEN INPUT: status 38, then the INPUT procedure: "USE INPUT 38", "OPEN INPUT 38".
      *>  - READ of the file, which is not open and is being opened in no mode: 47 (§1985:VII.1.3.5), and no procedure
      *>    applies: the file is in no mode once the refused OPEN has ended, exactly as before any OPEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5200C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FL ASSIGN TO "pb5200c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FL.
       01  LR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UI SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       UI-P.
           DISPLAY "USE INPUT " ST.
       UO SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       UO-P.
           DISPLAY "USE OUTPUT " ST.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FL.
           MOVE "ABCD" TO LR.
           WRITE LR.
           CLOSE FL WITH LOCK.
           OPEN OUTPUT FL.
           DISPLAY "OPEN OUTPUT " ST.
           OPEN INPUT FL.
           DISPLAY "OPEN INPUT " ST.
           READ FL.
           DISPLAY "READ " ST.
           EXIT PROGRAM.
       END PROGRAM PB5200C.
