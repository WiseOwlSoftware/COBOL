      *>--- conformance-case
      *> id: SR-13_16_3-20
      *> rules: [SR-13.16.3-20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR20 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.41.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRESWHEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-FLAG         PIC 9 VALUE 1.
       01  WS-REC.
           05  WS-A        PIC X(3).
           05  WS-B        PIC X(3) PRESENT WHEN WS-FLAG = 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO WS-A
           MOVE "DEF" TO WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
