      *>--- conformance-case
      *> id: 2002-SR-7_2_2-8
      *> rules: [2002-SR-7.2.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR8 (Compiler directives). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>DEFINE MYVAL AS 2
       01 W PIC X(5) VALUE "ALPHA".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY W
       >>IF MYVAL = 2
           DISPLAY "TWO"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
           DISPLAY "END"
           STOP RUN.
