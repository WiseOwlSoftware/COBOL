      *>--- conformance-case
      *> id: 2002-GR-8_5_2-p6
      *> rules: [2002-GR-8.5.2-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 p6 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATRULE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC 99 VALUE 12.
       01 NE PIC ZZ9.99.
       01 AN PIC X(6).
       PROCEDURE DIVISION.
           MOVE SRC TO NE
           MOVE SRC TO AN
           DISPLAY "[" NE "]"
           DISPLAY "[" AN "]"
           STOP RUN.
