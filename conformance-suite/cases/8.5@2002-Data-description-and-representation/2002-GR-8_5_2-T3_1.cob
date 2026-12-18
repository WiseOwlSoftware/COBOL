      *>--- conformance-case
      *> id: 2002-GR-8_5_2-T3_1
      *> rules: [2002-GR-8.5.2-T3.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 Table 3 row 1 (Data description and
      *> representation). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A          PIC A(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE WS-A REPLACING ALPHABETIC DATA BY "ZZZ"
           DISPLAY "[" WS-A "]"
           STOP RUN.
