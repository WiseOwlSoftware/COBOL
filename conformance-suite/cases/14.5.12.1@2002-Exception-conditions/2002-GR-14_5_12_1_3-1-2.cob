      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_3-1-2
      *> rules: [2002-GR-14.5.12.1.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.3 GR1 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NFPHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(4) VALUE "....".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D-PARA.
           DISPLAY "IN DECL".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PARA.
           STRING "ABCDEF" DELIMITED BY SIZE INTO T
               ON OVERFLOW DISPLAY "PHRASE"
           END-STRING
           DISPLAY "T=" T
           STRING "AB" DELIMITED BY SIZE INTO T
               ON OVERFLOW DISPLAY "WRONG PHRASE"
           END-STRING
           DISPLAY "T=" T
           STOP RUN.
