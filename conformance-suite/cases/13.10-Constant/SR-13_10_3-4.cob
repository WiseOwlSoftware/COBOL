      *>--- conformance-case
      *> id: SR-13_10_3-4
      *> rules: [SR-13.10.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR4 (Constant entry). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(12).
       01 C-LEN CONSTANT AS LENGTH OF WS-ITEM.
       01 WS-OTHER PIC X(C-LEN).
       01 WS-N PIC 99.
       PROCEDURE DIVISION.
           MOVE C-LEN TO WS-N
           DISPLAY WS-N
           MOVE FUNCTION LENGTH(WS-OTHER) TO WS-N
           DISPLAY WS-N
           STOP RUN.
