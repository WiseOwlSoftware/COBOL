      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_34-2
      *> rules: [2002-GR-14.5.12.1.5-T14.34, 2014-GR-14.6.12.1.5-T14.44,
      *>    2002-GR-9.1.12-T1.5, 2014-GR-9.1.12-T1.4,
      *>    GR-14.6.13.1.6-T13.59, 2002-GR-8.4.2.1.3-1,
      *>    2014-GR-8.4.2.1.3-1, GR-8.4.3.1.4-1]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 34 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-RECORD-OPERATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECREC5D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKD.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "LOCKD.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RO-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-RECORD-OPERATION.
       RO-PARA.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS(1:23) " " FS2.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAAAAAAAAA" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O SHARING WITH ALL OTHER F1
           OPEN I-O SHARING WITH ALL OTHER F2
           READ F1
           DISPLAY "F1 " FS1
           READ F2
           DISPLAY "F2 " FS2
           CLOSE F1 F2
           DISPLAY "CONTINUED"
           STOP RUN.
