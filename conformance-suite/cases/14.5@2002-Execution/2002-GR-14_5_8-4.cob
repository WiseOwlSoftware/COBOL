      *>--- conformance-case
      *> id: 2002-GR-14_5_8-4
      *> rules: [2002-GR-14.5.8-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.8 GR4 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC1 PIC 999 VALUE 123.
       01 SRC2 PIC V9(4) VALUE .0456.
       01 FE PIC +9.99E+99.
       PROCEDURE DIVISION.
           MOVE SRC1 TO FE
           DISPLAY FE
           MOVE SRC2 TO FE
           DISPLAY FE
           STOP RUN.
