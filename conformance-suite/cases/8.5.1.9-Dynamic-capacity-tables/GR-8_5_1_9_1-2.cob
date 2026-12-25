      *>--- conformance-case
      *> id: GR-8_5_1_9_1-2
      *> rules: [GR-8.5.1.9.1-2, GR-8.5.1.9.1-p1, 2014-GR-8.5.1.6.3-2,
      *>    2014-GR-8.5.1.6.3-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.9.1 GR2 (Dynamic-capacity tables). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X(3) OCCURS DYNAMIC CAPACITY IN TCAP
                    FROM 1.
       01  WCAP PIC 9(4).
       01  WCAP-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE "AAA" TO ELEM (1)
           MOVE "BBB" TO ELEM (2)
           MOVE "CCC" TO ELEM (3)
           MOVE TCAP TO WCAP
           DISPLAY ELEM (1)
           DISPLAY ELEM (3)
           MOVE WCAP TO WCAP-E
           DISPLAY WCAP-E
           STOP RUN.
