      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3-2
      *> rules: [2002-SR-8.3.1.1.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.3 SR2 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ONELTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 4.
       01 X PIC 99.
       01  A-E PIC X.
       01  X-E PIC Z9.
       PROCEDURE DIVISION.
       P.
           COMPUTE X = A * B
           MOVE A TO A-E
           DISPLAY "A=" A-E
           MOVE X TO X-E
           DISPLAY "X=" X-E
           STOP RUN.
