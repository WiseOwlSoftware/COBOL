      *>--- conformance-case
      *> id: GR-14_6_2_3_2-L2_6
      *> rules: [GR-14.6.2.3.2-L2.6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
           MOVE TAB-CAP TO WS-CAP
           DISPLAY WS-CAP
           DISPLAY TAB-E(1)
           DISPLAY TAB-E(2)
           STOP RUN.
