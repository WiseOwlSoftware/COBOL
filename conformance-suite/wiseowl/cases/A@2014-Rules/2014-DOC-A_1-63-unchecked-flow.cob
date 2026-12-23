      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-flow
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-FLOW-GLOBAL-EXIT, EC-FLOW-GLOBAL-GOBACK  the EXIT and the
      *>     GOBACK return.
      *> EC-FLOW-REPORT  the TERMINATE is not executed.
      *> EC-PROGRAM-ARG-MISMATCH  the call with a missing argument
      *>     proceeds.
      *> EC-LOCALE-INCOMPATIBLE  the comparison is answered: the
      *>     character without a place in the locale's order is not less
      *>     than "B" (section 4, LOCALE).
      *> EC-LOCALE-INVALID-PTR  the SET is not executed.
      *> EC-VALIDATE-VARYING  from 1.5 by 1 the counter is 1, then 2:
      *>     the first two receivers are stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163X.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAT-LOC.
       SPECIAL-NAMES.
           ALPHABET NAT-LOC FOR NATIONAL IS LOCALE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a163x.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS RP.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 PN PIC X(10) VALUE "D14A163XM".
       01 N1 PIC N VALUE NX"D800".
       01 N2 PIC N VALUE N"B".
       01 LP USAGE POINTER.
       01 ST PIC 9V9 VALUE 1.5.
       01 DT.
          05 DI PIC 9 OCCURS 4.
       01 RC.
          05 IT PIC 9 VALUE 7 OCCURS 2
             VARYING VX FROM ST BY 1 DESTINATION DI (VX).
       REPORT SECTION.
       RD RP.
       01 RHG TYPE REPORT HEADING.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(5) VALUE "TITLE".
       01 DEG TYPE DETAIL.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC 9 SOURCE N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING RHG.
       D1-P.
           DISPLAY "IN REPORT HEADING"
           PERFORM D2-P.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D2-P.
           TERMINATE RP
           DISPLAY "FLOW-REPORT GOES ON".
       END DECLARATIVES.
       M SECTION.
       M-P.
           CALL "D14A163XE"
           DISPLAY "GLOBAL-EXIT RETURNS"
           CALL "D14A163XG"
           DISPLAY "GLOBAL-GOBACK RETURNS"
           OPEN OUTPUT F
           INITIATE RP
           GENERATE DEG
           TERMINATE RP
           CLOSE F
           CALL PN USING N
           DISPLAY "ARG-MISMATCH GOES ON"
           IF N1 < N2
               DISPLAY "LOCALE-INCOMPATIBLE LESS"
           ELSE
               DISPLAY "LOCALE-INCOMPATIBLE NOT LESS"
           END-IF
           SET LP TO NULL
           SET LOCALE LC_ALL TO LP
           DISPLAY "INVALID-PTR GOES ON"
           MOVE ZEROS TO DT
           VALIDATE RC
           DISPLAY "VALIDATE-VARYING " DT
           STOP RUN.
       END PROGRAM D14A163X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163XM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       PROCEDURE DIVISION USING A B.
           DISPLAY "CALLED " A
           GOBACK.
       END PROGRAM D14A163XM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163XE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "d14a163x17"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           DISPLAY "IN GLOBAL DECL"
           PERFORM D2-P.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D2-P.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           READ F1
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM D14A163XE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163XG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "d14a163x18"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1-P.
           DISPLAY "IN GLOBAL DECL"
           PERFORM D2-P.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D2-P.
           GOBACK.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           READ F1
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM D14A163XG.
