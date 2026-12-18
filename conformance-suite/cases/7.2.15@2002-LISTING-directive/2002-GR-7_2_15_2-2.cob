      *>--- conformance-case
      *> id: 2002-GR-7_2_15_2-2
      *> rules: [2002-GR-7.2.15.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.15.2 GR2 (LISTING directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 12.
       01 WS-B PIC 9(3) VALUE 30.
       >>LISTING OFF
       01 WS-C PIC 9(3) VALUE 0.
       >>LISTING ON
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD WS-A WS-B GIVING WS-C
           DISPLAY "SUM " WS-C
           DISPLAY "LISTING OK"
           STOP RUN.
