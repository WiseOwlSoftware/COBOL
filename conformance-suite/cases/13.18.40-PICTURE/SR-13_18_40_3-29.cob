      *>--- conformance-case
      *> id: SR-13_18_40_3-29
      *> rules: [SR-13.18.40.3-29, 2014-SR-13.18.40.2-8,
      *>    2014-SR-13.18.40.5-p6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR29 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.40.5 GR6b) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTINS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E-CUR   PIC $$$.$$.
       01 E-SIGN  PIC +++.++.
       PROCEDURE DIVISION.
           MOVE 12.5 TO E-CUR
           DISPLAY "[" E-CUR "]"
           MOVE 1.23 TO E-CUR
           DISPLAY "[" E-CUR "]"
           MOVE -1.5 TO E-SIGN
           DISPLAY "[" E-SIGN "]"
           STOP RUN.
