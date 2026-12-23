      *>--- conformance-case
      *> id: 2002-GR-8_1_2-T2_3
      *> rules: [2002-GR-8.1.2-T2.3, 2014-GR-8.1.2-p2,
      *>    2014-GR-8.1.2-T2.3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.1.2 Table 2 row 3 (Character sets). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARSET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS_TEXT PIC X(10) VALUE "AB" & "CD".
       PROCEDURE DIVISION.
           DISPLAY WS_TEXT(1:4)
           DISPLAY "+-*/=$,;.'()><&:_"
           STOP RUN.
