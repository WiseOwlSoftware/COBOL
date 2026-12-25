      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_1-p2
      *> rules: [2002-GR-14.5.2.1.1-p2, 2014-GR-14.6.2.1.1-p2,
      *>    2014-GR-14.6.3-p7, 2002-GR-14.5.3-p7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.1 p2 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG1 PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG1 RETURNING RES.
       P1.
           COMPUTE RES = ARG1 * 2
           GOBACK.
       P2.
           DISPLAY "STILL ACTIVE".
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 21.
       01 B PIC 9(4) VALUE 0.
       01  B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLER(A) TO B
           MOVE B TO B-E
           DISPLAY B-E
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
