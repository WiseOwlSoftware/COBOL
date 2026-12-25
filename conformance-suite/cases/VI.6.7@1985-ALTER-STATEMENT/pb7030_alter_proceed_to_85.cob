      *>--- conformance-case
      *> id: pb7030_alter_proceed_to_85
      *> rules: [1985-SR-VI.6.7.3-1, 1985-FMT-VI.6.7.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.7.3 SR1 - procedure-name-1 names a paragraph that
      *> contains a single sentence consisting of a GO TO statement
      *> without the DEPENDING phrase (P1 below). §1985:VI.6.7.4 GR1 -
      *> executing ALTER changes the GO TO in P1 so later executions go
      *> to procedure-name-2. Visits: P1 goes to P2 (VISIT P2 1); P2
      *> alters P1 TO PROCEED TO P3 (the optional words) and returns to
      *> START-P, so P1 now goes to P3 (VISIT P3); P3 alters P1 TO P2
      *> (without PROCEED TO) and, in the same statement, P1B (never
      *> executed) TO PROCEED TO P2: one statement may alter several
      *> paragraphs. So the third pass reaches P2 (VISIT P2 2)
      *> and stops. L fails if the first pass goes to P3 or the altered
      *> GO TO is not changed back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CX PIC X.
       PROCEDURE DIVISION.
       START-P.
           GO TO P1.
       P1.
           GO TO P2.
       P2.
           ADD 1 TO CNT.
           MOVE CNT TO CX.
           DISPLAY "VISIT P2 " CX.
           IF CNT = 2 STOP RUN.
           ALTER P1 TO PROCEED TO P3.
           GO TO START-P.
       P3.
           DISPLAY "VISIT P3".
           ALTER P1 TO P2 P1B TO PROCEED TO P2.
           GO TO START-P.
       P1B.
           GO TO P2.
