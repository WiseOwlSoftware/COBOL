      *>--- conformance-case
      *> id: 2002-GR-11_8-p1
      *> rules: [2002-GR-11.8-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8 p1 (Identification division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTTEST.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 7.
       01 B PIC 9 VALUE 2.
       01 S PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           ADD A TO B GIVING S
           DISPLAY S
           DISPLAY "OPTIONS OK"
           STOP RUN.
