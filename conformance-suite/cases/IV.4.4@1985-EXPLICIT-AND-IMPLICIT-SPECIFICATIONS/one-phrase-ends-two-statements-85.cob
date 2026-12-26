      *>--- conformance-case
      *> id: one-phrase-ends-two-statements-85
      *> rules: [1985-GR-IV.4.4.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.4.4, implicit scope terminators, item 2: "Within any
      *> statement containing another statement, the next phrase of the
      *> containing statement following the contained statement
      *> terminates the scope of any unterminated contained statement."
      *> The inner IF has its ELSE already, so the last ELSE is the
      *> next phrase of the outer IF. It ends two statements that are
      *> not terminated: the ADD and the inner IF that contains it.
      *> RUN A, F = 2: the outer ELSE is executed: OUTER.
      *> RUN B, F = 1, G = 1: the inner IF is true: P.
      *> RUN C, F = 1, G = 2, N = 999: the ADD has a size error: SE.
      *> RUN D, F = 1, G = 2, N = 5: the ADD has none: no line, N is 6.
      *> Fails if a phrase ends the innermost statement alone: the last
      *> ELSE is then a second ELSE of the inner IF and is refused, or
      *> OUTER stands under another run than A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ELSE2END.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC 9.
       01  G PIC 9.
       01  N PIC 999.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RUN A".
           MOVE 2 TO F.
           MOVE 1 TO G.
           MOVE 5 TO N.
           PERFORM TEST-PARA.
           DISPLAY "RUN B".
           MOVE 1 TO F.
           PERFORM TEST-PARA.
           DISPLAY "RUN C".
           MOVE 2 TO G.
           MOVE 999 TO N.
           PERFORM TEST-PARA.
           DISPLAY "RUN D".
           MOVE 5 TO N.
           PERFORM TEST-PARA.
           MOVE N TO N-E.
           DISPLAY "N IS" N-E.
           STOP RUN.
       TEST-PARA.
           IF F = 1
               IF G = 1
                   DISPLAY "P"
               ELSE
                   ADD 1 TO N
                       ON SIZE ERROR DISPLAY "SE"
           ELSE
               DISPLAY "OUTER".
