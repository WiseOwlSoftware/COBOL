      *>--- conformance-case
      *> id: 2002-GR-5_4-3
      *> rules: [2002-GR-5.4-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:5.4 GR3 (Description techniques). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRULE.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-AREA VALUE "ABC".
          03 T-EL PIC X OCCURS 3.
       01 W-X PIC 9V99 VALUE 4.00.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY T-EL (W-X - 2)
           STOP RUN.
