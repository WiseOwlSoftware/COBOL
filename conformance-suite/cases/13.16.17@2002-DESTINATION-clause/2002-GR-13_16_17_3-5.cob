      *>--- conformance-case
      *> id: 2002-GR-13_16_17_3-5
      *> rules: [2002-GR-13.16.17.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.17.3 GR5 (DESTINATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DESTVARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-REC.
           05  IN-ITEM PIC 9 OCCURS 3 TIMES
               VARYING V1 FROM 1 BY 1
               DESTINATION IS OUT-ITEM (V1).
       01  OUT-TBL.
           05  OUT-ITEM PIC 9 OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "123" TO IN-REC
           MOVE ZEROS TO OUT-TBL
           VALIDATE IN-REC
           DISPLAY OUT-TBL
           DISPLAY OUT-ITEM (3) OUT-ITEM (1)
           STOP RUN.
