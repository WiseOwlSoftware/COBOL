      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1-p4
      *> rules: [2002-GR-14.5.12.1-p4, 2014-GR-14.6.12.1-p4,
      *>    2014-GR-14.7.4-2, 2014-GR-14.7.4-L3.2,
      *>    2014-GR-14.6.12.1.5-T14.116, 2002-GR-14.6.4-L3.2,
      *>    2002-GR-14.5.12.1-p5, 2002-GR-14.5.12.1.5-T14.105]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1 p4 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCSTAT.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ZD-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       ZD-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-SIZE-ZERO-DIVIDE"
               DISPLAY "OK"
           ELSE
               DISPLAY "BAD"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "START"
           DIVIDE Z INTO A GIVING R
           DISPLAY "NOT REACHED"
           STOP RUN.
