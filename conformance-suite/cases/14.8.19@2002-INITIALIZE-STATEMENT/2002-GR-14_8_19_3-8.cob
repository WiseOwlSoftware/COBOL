      *>--- conformance-case
      *> id: 2002-GR-14_8_19_3-8
      *> rules: [2002-GR-14.8.19.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.19.3 GR8 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITOVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A           PIC X(5) VALUE "HELLO".
           05  B           PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           INITIALIZE A REPLACING ALPHANUMERIC DATA BY B.
           DISPLAY A.
           DISPLAY B.
           STOP RUN.
