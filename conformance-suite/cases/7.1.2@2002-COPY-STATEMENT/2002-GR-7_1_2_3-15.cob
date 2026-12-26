      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-15
      *> rules: [2002-GR-7.1.2.3-15,
      *>    2014-GR-7.2.2.3-14, 2002-GR-7.1.2.3-10]
      *> accept: [2002, 2014]
      *> files: [MSGTXT.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.3 GR15 (COPY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYRPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY MSGTXT REPLACING ==MSG-TEXT== BY =="*> COPY X"==.
           COPY MSGTXT REPLACING MSG-TEXT BY WS-A.
           STOP RUN.
