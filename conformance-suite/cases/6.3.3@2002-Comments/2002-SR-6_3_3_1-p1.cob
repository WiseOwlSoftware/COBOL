      *>--- conformance-case
      *> id: 2002-SR-6_3_3_1-p1
      *> rules: [2002-SR-6.3.3.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.3.3.1 p1 (Comments). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       *> COMMENT LINE BEFORE THE IDENTIFICATION DIVISION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOATC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           *> COMMENT LINE STARTING IN AREA B
       01 W-X PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
       *> COMMENT LINE STARTING IN AREA A
           DISPLAY W-X
           *> DISPLAY "BAD"
           DISPLAY "END"
           STOP RUN.
