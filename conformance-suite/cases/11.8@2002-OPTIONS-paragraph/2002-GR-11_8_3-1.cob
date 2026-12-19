      *>--- conformance-case
      *> id: 2002-GR-11_8_3-1
      *> rules: [2002-GR-11.8.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.3 GR1 (OPTIONS paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Clauses in OPTIONS 'apply to ... all source elements contained
      *> in that source element'; inner gets STANDARD: 1/3*3 = .999...
      *> truncated into 9V99 = 0.99; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "INNERP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99 VALUE 0.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = 1 / 3 * 3
           MOVE R TO E
           DISPLAY "INNER " E
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
