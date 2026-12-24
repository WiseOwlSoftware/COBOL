      *>--- conformance-case
      *> id: 2014-GR-13_18_62_3-3
      *> rules: [2014-GR-13.18.62.3-3]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.62.3 GR3 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4205.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
          05 B PIC 9.
             88 B-BAD VALUE 5 IS INVALID.
          05 C PIC 9.
       01 S.
          05 N1 PIC X VALIDATE-STATUS "N"
               WHEN NO ERROR ON FORMAT CONTENT
               FOR A.
          05 N2 PIC X VALIDATE-STATUS "N"
               WHEN NO ERROR ON FORMAT CONTENT
               FOR B.
          05 N3 PIC X VALIDATE-STATUS "N"
               WHEN NO ERROR ON FORMAT CONTENT
               FOR C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "X51" TO REC
           MOVE "---" TO S
           VALIDATE REC
           DISPLAY "[" S "]"
           STOP RUN.
