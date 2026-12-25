      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_58-2
      *> rules: [2002-GR-14.5.12.1.5-T14.58, 2014-GR-14.9.44.3-16,
      *>    2014-GR-14.6.12.1.5-T14.69, 2002-GR-14.8.44.3-16,
      *>    GR-14.9.48.4-16, GR-14.6.13.1.6-T13.94]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 58 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OVERFLOW-UNSTRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSOVD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(11) VALUE "AAA,BBB,CCC".
       01 R1 PIC X(3).
       01 R2 PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-UNSTRING.
       D1-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           UNSTRING SRC DELIMITED BY "," INTO R1 R2
           END-UNSTRING
           DISPLAY R1 "/" R2
           DISPLAY "CONTINUED"
           STOP RUN.
