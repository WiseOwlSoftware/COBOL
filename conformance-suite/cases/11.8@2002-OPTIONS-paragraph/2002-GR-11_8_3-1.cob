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
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       01 R PIC 9V99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = 1 / 3 * 3
           DISPLAY "INNER " R
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
