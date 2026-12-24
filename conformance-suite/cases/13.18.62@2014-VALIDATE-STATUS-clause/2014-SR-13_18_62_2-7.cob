      *>--- conformance-case
      *> id: 2014-SR-13_18_62_2-7
      *> rules: [2014-SR-13.18.62.2-7]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.62.2 SR7 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSLEGAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 REC.
          05 R OCCURS 2.
             10 T PIC 9 OCCURS 2.
       01 REC2.
          05 U PIC 9 OCCURS 1 TO 3 DEPENDING ON N.
       01 M PIC X VALIDATE-STATUS "E" WHEN ERROR FOR T (2 1).
       01 S.
          05 SR OCCURS 2.
             10 SM PIC X OCCURS 2
                    VALIDATE-STATUS "E" WHEN ERROR FOR T.
       01 O.
          05 OM PIC X OCCURS 3
               VALIDATE-STATUS "E" WHEN ERROR FOR U.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "12X4" TO REC
           MOVE "1X3" TO REC2
           MOVE "-" TO M
           MOVE "----" TO S
           MOVE "---" TO O
           VALIDATE REC
           VALIDATE REC2
           DISPLAY "M=[" M "] S=[" S "] O=[" O "]"
           STOP RUN.
