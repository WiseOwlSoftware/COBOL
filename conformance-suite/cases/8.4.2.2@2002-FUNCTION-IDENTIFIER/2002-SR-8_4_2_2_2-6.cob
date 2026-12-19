      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-6
      *> rules: [2002-SR-8.4.2.2.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR6 (Function-identifier). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(2) VALUE 5.
       01 R PIC 9(3).
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MAX(A, 7, A + 10)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION INTEGER(A * 3 / 2)
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
