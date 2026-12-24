      *>--- conformance-case
      *> id: 2002-GR-11_8-p1
      *> rules: [2002-GR-11.8-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:11.8 p1 (Identification division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item; S is
      *> PIC 99, so its DISPLAY form is the implementor's. The OPTIONS
      *> paragraph with ARITHMETIC IS STANDARD is valid 2002; by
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
       01 E PIC Z9.
       PROCEDURE DIVISION.
           ADD A B GIVING S
           MOVE S TO E
           DISPLAY E
           DISPLAY "OPTIONS OK"
           STOP RUN.
