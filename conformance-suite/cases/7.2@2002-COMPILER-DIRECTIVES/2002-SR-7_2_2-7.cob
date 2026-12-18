      *>--- conformance-case
      *> id: 2002-SR-7_2_2-7
      *> rules: [2002-SR-7.2.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR7 (Compiler directives). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CHECKING PIC X(5) VALUE "ALPHA".
       01  LISTING  PIC 9(3) VALUE 42.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 8 TO LISTING
           DISPLAY CHECKING
           DISPLAY LISTING
           MOVE "BETA " TO CHECKING
           DISPLAY CHECKING
           STOP RUN.
