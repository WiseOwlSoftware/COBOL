      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3-4
      *> rules: [2002-SR-8.3.1.1.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.3 SR4 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HYPHTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 END--IF  PIC X(3) VALUE "ABC".
       01 MOVE--A  PIC 9 VALUE 7.
       01  MOVE--A-E PIC X.
       PROCEDURE DIVISION.
           DISPLAY END--IF
           MOVE 5 TO MOVE--A
           MOVE MOVE--A TO MOVE--A-E
           DISPLAY MOVE--A-E
           STOP RUN.
