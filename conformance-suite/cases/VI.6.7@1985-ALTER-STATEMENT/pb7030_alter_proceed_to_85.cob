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
      *> (without PROCEED TO) and, in the same statement, P1B TO PROCEED
      *> TO P1D: §1985:VI.6.7.2 lets one statement alter several
      *> paragraphs. So the third pass reaches P2 (VISIT P2 2), which
      *> goes to P1B, and P1B, whose GO TO names P1C, to P1D
      *> (P1B ALTERED). Fails if the first pass goes to P3, the altered
      *> GO TO is not changed back, or only the first pair of a
      *> statement is carried out (P1B NOT ALTERED).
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
           IF CNT = 2 GO TO P1B.
           ALTER P1 TO PROCEED TO P3.
           GO TO START-P.
       P3.
           DISPLAY "VISIT P3".
           ALTER P1 TO P2 P1B TO PROCEED TO P1D.
           GO TO START-P.
       P1B.
           GO TO P1C.
       P1C.
           DISPLAY "P1B NOT ALTERED".
           STOP RUN.
       P1D.
           DISPLAY "P1B ALTERED".
           STOP RUN.
