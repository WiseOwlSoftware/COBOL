      *>--- conformance-case
      *> id: pb7522-control-held-bound-2002
      *> rules: [2002-GR-13.16.15.3-3, 2002-GR-8.4.1.2.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - a CONTROL operand's subscript is evaluated, and
      *> range-tested (§2002:8.4.1.2.3 GR2, EC-BOUND-SUBSCRIPT), by each
      *> GENERATE that processes the report, and by nothing before it:
      *> I holds 9 when the program starts and at the INITIATE, which
      *> references no control data item, and the first two GENERATEs
      *> run with I = 1 and I = 2. The third GENERATE, with I = 9, raises
      *> EC-BOUND-SUBSCRIPT; the declarative shows it, and the fatal
      *> condition then ends the run unit.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522CB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb7522-control-held-bound-2002.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 K PIC X OCCURS 2.
       01 I PIC 9 VALUE 9.
       REPORT SECTION.
       RD R-1 CONTROL IS K(I).
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X SOURCE K(1).
       PROCEDURE DIVISION.
       DECLARATIVES.
       BOUND-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       BOUND-PARA.
           DISPLAY "BOUND " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "AB" TO WS-T
           OPEN OUTPUT RPT
           INITIATE R-1
           DISPLAY "INITIATE"
           MOVE 1 TO I
           GENERATE DL
           DISPLAY "GENERATE 1"
           MOVE 2 TO I
           GENERATE DL
           DISPLAY "GENERATE 2"
           MOVE 9 TO I
           GENERATE DL
           DISPLAY "NOT REACHED"
           STOP RUN.
