      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-12
      *> rules: [2002-SR-12.2.7.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.2 SR12 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPO1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UPPER-CASE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOWER-CASE PIC X(3) VALUE "abc".
       01 WS-OUT     PIC X(3).
       PROCEDURE DIVISION.
           MOVE UPPER-CASE(LOWER-CASE) TO WS-OUT
           DISPLAY WS-OUT
           DISPLAY LOWER-CASE
           STOP RUN.
