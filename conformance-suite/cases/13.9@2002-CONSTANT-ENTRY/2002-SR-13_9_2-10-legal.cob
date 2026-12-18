      *>--- conformance-case
      *> id: 2002-SR-13_9_2-10-legal
      *> rules: [2002-SR-13.9.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR10 (Constant entry). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC           PIC X(12).
       01  WS-GRP.
           05  WS-A         PIC X(3).
           05  WS-B         PIC X(5).
       01  C-REC  CONSTANT AS LENGTH OF WS-REC.
       01  C-GRP  CONSTANT AS LENGTH OF WS-GRP.
       01  WS-N             PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE C-REC TO WS-N
           DISPLAY WS-N
           MOVE C-GRP TO WS-N
           DISPLAY WS-N
           STOP RUN.
