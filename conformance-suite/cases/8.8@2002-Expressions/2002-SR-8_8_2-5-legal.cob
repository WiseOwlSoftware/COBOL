      *>--- conformance-case
      *> id: 2002-SR-8_8_2-5-legal
      *> rules: [2002-SR-8.8.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 SR5 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Suite rule:
      *> never DISPLAY a boolean item. Both COMPUTEs use only pairs
      *> Table 5 marks P, so the form is valid; R1=1011 and R2=0110 per
      *> GR6/GR7. Compare instead of DISPLAY; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BA PIC 1(4) VALUE B"1100".
       01 BB PIC 1(4) VALUE B"1010".
       01 BC PIC 1(4) VALUE B"0000".
       01 R1 PIC 1(4) VALUE B"0000".
       01 R2 PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
           COMPUTE R1 = B-NOT (BA B-AND B-NOT BB) B-OR BC
           COMPUTE R2 = (BA B-XOR BB) B-AND B-NOT (BC)
           IF R1 = B"1011"
               DISPLAY "R1 OK"
           ELSE
               DISPLAY "R1 BAD"
           END-IF
           IF R2 = B"0110"
               DISPLAY "R2 OK"
           ELSE
               DISPLAY "R2 BAD"
           END-IF
           STOP RUN.
