      *>--- conformance-case
      *> id: GR-14_6_2_3_2-L2_6
      *> rules: [GR-14.6.2.3.2-L2.6, GR-14.6.2.3.2-p3,
      *>    2014-GR-14.6.2.1.2.1-L2.5]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.3.2 GRL2.6 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNCAP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 TAB-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN TAB-CAP
                FROM 2 TO 10 INITIALIZED.
       01 WS-CAP PIC 9(3).
       01  WS-CAP-E PIC ZZ9.
       01  TAB-E-E1 PIC ZZ9.
       01  TAB-E-E2 PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE TAB-CAP TO WS-CAP
           MOVE WS-CAP TO WS-CAP-E
           DISPLAY WS-CAP-E
           MOVE TAB-E (1) TO TAB-E-E1
           DISPLAY TAB-E-E1
           MOVE TAB-E (2) TO TAB-E-E2
           DISPLAY TAB-E-E2
           STOP RUN.
