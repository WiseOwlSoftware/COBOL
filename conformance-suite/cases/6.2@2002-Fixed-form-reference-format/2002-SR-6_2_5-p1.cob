      *>--- conformance-case
      *> id: 2002-SR-6_2_5-p1
      *> rules: [2002-SR-6.2.5-p1, 2014-SR-6.3.5-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6.2.5 p1 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.

       PROGRAM-ID. BLANKLN.

       DATA DIVISION.

       WORKING-STORAGE SECTION.

       01 X PIC 9 VALUE 1.

       01  X-E PIC X.
       PROCEDURE DIVISION.

           DISPLAY

               "A"

           ADD

               2

               TO X

           MOVE X TO X-E
           DISPLAY X-E

           STOP RUN.
