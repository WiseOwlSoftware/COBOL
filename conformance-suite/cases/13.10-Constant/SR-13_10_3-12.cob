      *>--- conformance-case
      *> id: SR-13_10_3-12
      *> rules: [SR-13.10.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR12 (Constant entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-A           PIC X(4).
           05  WS-B           PIC X(6).
       01  WS-ITEM            PIC X(7).
       01  C-BLEN CONSTANT AS BYTE-LENGTH OF WS-ITEM.
       01  C-LEN  CONSTANT AS LENGTH OF WS-GRP.
       01  WS-OUT1            PIC 99.
       01  WS-OUT2            PIC 99.
       PROCEDURE DIVISION.
           MOVE C-BLEN TO WS-OUT1
           MOVE C-LEN  TO WS-OUT2
           DISPLAY WS-OUT1
           DISPLAY WS-OUT2
           STOP RUN.
