*>--- conformance-case
*> id: f3_when_nonfatal_abandons_the_statement
*> rules: [GR-14.9.28.4-20, GR-14.6.13.1.4-2]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> 14.6.13.1.4: when checking for a nonfatal condition is enabled "processing of the statement is interrupted" and,
      *> 2), with a matching WHEN phrase, "Execution of the imperative statement in the WHEN phrase completes as specified in
      *> the rules for the PERFORM statement ... If a conditional phrase with a NOT phrase is specified in the interrupted
      *> statement, the imperative-statement in that phrase is also not executed." 14.9.28.4 GR20: "If the exception
      *> condition was nonfatal, execution continues with an implicit CONTINUE statement immediately following the statement
      *> in imperative-statement-1 in which the exception condition occurred." A condition propagated by a function belongs
      *> to the statement that holds the reference (14.9.33.4 GR2 a) 2.).
      *>   COMPUTE stores nothing            => W, N1 5
      *>   IF runs neither branch            => W, N2
      *>   STRING: no transfer, no NOT phrase => W, N3 --
      *>   EVALUATE selects nothing          => W, N4
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RAISER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R RAISING EC-USER-A.
       P.
           MOVE 1 TO R
           GOBACK RAISING EXCEPTION EC-USER-A.
       END FUNCTION RAISER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F3ABAND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RAISER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 5.
       01 XD PIC X.
       01 S PIC X(2) VALUE "--".
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               COMPUTE X = RAISER + 1
               MOVE X TO XD
               DISPLAY "N1 " XD
               IF RAISER = 1 DISPLAY "THEN" ELSE DISPLAY "ELSE" END-IF
               DISPLAY "N2"
               STRING RAISER "Z" DELIMITED BY SIZE INTO S
                   NOT ON OVERFLOW DISPLAY "NOT-PHRASE"
               END-STRING
               DISPLAY "N3 " S
               EVALUATE RAISER WHEN 1 DISPLAY "ONE" WHEN OTHER DISPLAY "OTHER" END-EVALUATE
               DISPLAY "N4"
           WHEN EC-USER-A
               DISPLAY "W"
           END-PERFORM
           STOP RUN.
