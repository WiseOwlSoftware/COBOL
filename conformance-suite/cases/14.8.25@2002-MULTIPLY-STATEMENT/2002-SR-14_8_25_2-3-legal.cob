      *>--- conformance-case
      *> id: 2002-SR-14_8_25_2-3-legal
      *> rules: [2002-SR-14.8.25.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.25.2 SR3 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 VALUE 4.
       01 Y PIC 99.9.
       01 Z PIC 999.
       01  X-E PIC Z9.
       01  Z-E PIC ZZ9.
       PROCEDURE DIVISION.
           MULTIPLY 3 BY X.
           MOVE X TO X-E
           DISPLAY X-E.
           MULTIPLY 2.5 BY 4 GIVING Y.
           DISPLAY Y.
           MULTIPLY -6 BY -7 GIVING Z.
           MOVE Z TO Z-E
           DISPLAY Z-E.
           STOP RUN.
