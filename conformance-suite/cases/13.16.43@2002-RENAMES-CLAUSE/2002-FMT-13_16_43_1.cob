      *>--- conformance-case
      *> id: 2002-FMT-13_16_43_1
      *> rules: [2002-FMT-13.16.43.1, 2014-FMT-13.18.45.1,
      *>    FMT-13.18.45.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.43.1 (RENAMES clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-1.
          05 FLD-A PIC X(3) VALUE "ABC".
          05 FLD-B PIC X(3) VALUE "DEF".
          05 FLD-C PIC X(3) VALUE "GHI".
       66 FLD-AB RENAMES FLD-A THRU FLD-B.
       66 FLD-CC RENAMES FLD-C.
       PROCEDURE DIVISION.
           DISPLAY FLD-AB.
           DISPLAY FLD-CC.
           STOP RUN.
