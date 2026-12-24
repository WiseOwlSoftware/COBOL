      *>--- conformance-case
      *> id: SR-11_6_3-7
      *> rules: [SR-11.6.3-7, 2014-SR-11.6.2-7]
      *> accept: {from: 2014}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.6.3 SR7 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.6.3 SR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 2.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "PARAMETERS: " WS-COUNT-E
           DISPLAY "IFACE OK"
           STOP RUN.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE USING P1 P2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1
           CLASS P2.
       PROCEDURE DIVISION.
       END INTERFACE IFACE.
