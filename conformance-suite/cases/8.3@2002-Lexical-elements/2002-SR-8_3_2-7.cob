      *>--- conformance-case
      *> id: 2002-SR-8_3_2-7
      *> rules: [2002-SR-8.3.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.2 SR7 (Lexical elements). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLONTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-POS  PIC 9(2) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-TEXT(3:4)
           DISPLAY WS-TEXT(8:)
           DISPLAY WS-TEXT(WS-POS:2)
           STOP RUN.
