      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1-2
      *> rules: [2002-SR-8.3.1.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1 SR2 (Character-strings). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CHECKING PIC X(3) VALUE "ABC".
       01 LISTING PIC 9 VALUE 7.
       01  LISTING-E PIC X.
       PROCEDURE DIVISION.
           DISPLAY CHECKING
           MOVE LISTING TO LISTING-E
           DISPLAY LISTING-E
           STOP RUN.
