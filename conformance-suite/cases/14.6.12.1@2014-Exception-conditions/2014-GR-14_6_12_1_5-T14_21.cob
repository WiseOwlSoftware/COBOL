      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_21
      *> rules: [2014-GR-14.6.12.1.5-T14.21]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 21 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EC-FLOW (level 2) enables and selects its level-3 names.
       >>TURN EC-FLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOWL2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       FL-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW.
       FL-PARA.
           DISPLAY "CAUGHT " FUNCTION EXCEPTION-STATUS(1:15).
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "START"
           MOVE "A" TO SR
           RELEASE SR
           DISPLAY "NOT REACHED"
           STOP RUN.
