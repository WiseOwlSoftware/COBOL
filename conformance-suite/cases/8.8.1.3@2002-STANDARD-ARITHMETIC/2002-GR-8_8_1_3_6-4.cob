      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_6-4
      *> rules: [2002-GR-8.8.1.3.6-4]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.6 GR4 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPZERO.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 0.
       01 B PIC 9 VALUE 0.
       01 X PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           COMPUTE X = A ** B
               ON SIZE ERROR
                   DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR
                   DISPLAY "NO SIZE ERROR"
           END-COMPUTE
           STOP RUN.
