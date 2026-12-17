      *>--- conformance-case
      *> id: 2002-GR-8_5_1_2-p3
      *> rules: [2002-GR-8.5.1.2-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.2 p3 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OUTER-GRP.
           05  INNER-A.
               10  ITEM-1  PIC X(2) VALUE "AB".
               10  ITEM-2  PIC X(2) VALUE "CD".
           05  INNER-B.
               10  ITEM-3  PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
           DISPLAY INNER-A.
           DISPLAY INNER-B.
           DISPLAY OUTER-GRP.
           MOVE "XY" TO ITEM-1.
           DISPLAY INNER-A.
           DISPLAY OUTER-GRP.
           STOP RUN.
