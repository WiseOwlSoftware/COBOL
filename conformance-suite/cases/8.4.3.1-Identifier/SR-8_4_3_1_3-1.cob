      *>--- conformance-case
      *> id: SR-8_4_3_1_3-1
      *> rules: [SR-8.4.3.1.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.1.3 SR1 (Identifier). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.1.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS.
          05 IDX-TAB VALUE "312".
             10 IDX PIC 9 OCCURS 3 TIMES.
          05 NAMES VALUE "ALPHABRAVOCHARL".
             10 NM PIC X(5) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           DISPLAY NM (IDX (1))
           DISPLAY NM (IDX (2)) (IDX (3) : 2)
           DISPLAY NM OF NAMES (IDX OF IDX-TAB (3)) (IDX (1) : 1)
           STOP RUN.
