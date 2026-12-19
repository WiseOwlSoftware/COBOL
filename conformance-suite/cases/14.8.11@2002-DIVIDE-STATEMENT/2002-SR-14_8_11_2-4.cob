      *>--- conformance-case
      *> id: 2002-SR-14_8_11_2-4
      *> rules: [2002-SR-14.8.11.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.11.2 SR4 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVREM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 7.
       01 B PIC 9V9(15) VALUE 2.5.
       01 Q PIC 9(4) VALUE 0.
       01 R PIC 9(17) VALUE 0.
       01  Q-E PIC ZZZ9.
       01  R-E PIC ZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE A BY B GIVING Q REMAINDER R.
           MOVE Q TO Q-E
           DISPLAY Q-E.
           MOVE R TO R-E
           DISPLAY R-E.
           STOP RUN.
