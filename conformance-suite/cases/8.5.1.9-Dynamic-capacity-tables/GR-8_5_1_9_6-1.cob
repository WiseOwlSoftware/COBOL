      *>--- conformance-case
      *> id: GR-8_5_1_9_6-1
      *> rules: [GR-8.5.1.9.6-1, 2014-GR-8.5.1.6.3.2-p1,
      *>    2014-GR-8.5.1.6.3.6-1, GR-8.5.1.9.3-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.9.6 GR1 (Dynamic-capacity tables). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.5.1.9.6 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  ELEM PIC X(3) OCCURS DYNAMIC CAPACITY IN ELEM-CAP
                    FROM 1 TO 10 INITIALIZED.
       01  SHOW-CAP PIC 99.
       01  SHOW-CAP-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "XYZ" TO ELEM(12)
           MOVE ELEM-CAP TO SHOW-CAP
           MOVE SHOW-CAP TO SHOW-CAP-E
           DISPLAY "CAP AFTER " SHOW-CAP-E
           DISPLAY "ELEM12 " ELEM(12)
           STOP RUN.
