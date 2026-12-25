      *>--- conformance-case
      *> id: GR-8_5_1_9_1-1
      *> rules: [GR-8.5.1.9.1-1, GR-8.5.1.9.1-p1, GR-8.5.1.9.3-p1,
      *>    2014-GR-8.5.1.6.3-1, 2014-GR-8.5.1.6.3-p1,
      *>    2014-GR-8.5.1.6.3.2-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.9.1 GR1 (Dynamic-capacity tables). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS DYNAMIC CAPACITY IN TCAP
                    FROM 1 TO 10 INITIALIZED.
       01  SHOW-CAP PIC 99.
       01  SHOW-CAP-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE TCAP TO SHOW-CAP
           MOVE SHOW-CAP TO SHOW-CAP-E
           DISPLAY SHOW-CAP-E
           MOVE "A" TO ELEM (3)
           MOVE TCAP TO SHOW-CAP
           MOVE SHOW-CAP TO SHOW-CAP-E
           DISPLAY SHOW-CAP-E
           DISPLAY ELEM (3)
           STOP RUN.
