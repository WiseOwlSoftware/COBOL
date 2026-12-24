*>--- conformance-case
*> id: f3_when_exit_paragraph_section
*> rules: [GR-14.9.14.4-6, GR-14.9.14.4-7, GR-14.9.28.4-1, GR-14.9.28.4-20]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
      *> 14.9.14.4 GR6: EXIT PARAGRAPH passes control "to an implicit CONTINUE statement immediately following the last
      *> explicit statement of the current paragraph, preceding any return mechanisms for that paragraph". GR7: EXIT SECTION
      *> passes it past the last paragraph of the current section, "preceding any return mechanisms for that section".
      *> The current paragraph and section of a WHEN phrase are those the PERFORM statement is written in. So neither the
      *> rest of imperative-statement-1 (NO-n), nor WHEN COMMON, nor FINALLY, nor the statement after END-PERFORM runs,
      *> and the PERFORM of the paragraph or section returns.
      *>   leg 1  EXIT PARAGRAPH in a WHEN, performed paragraph, twice  => W1 R1 W1 R1
      *>   leg 2  EXIT SECTION in a WHEN, performed section, twice      => W2 R2 W2 R2
      *>   leg 3  EXIT PARAGRAPH after a FATAL condition: control leaves the PERFORM, so GR20's termination is not reached
      *>          => W3 NEXT-P
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F3XPARA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM 2 TIMES PERFORM ONE-P DISPLAY "R1" END-PERFORM
           PERFORM 2 TIMES PERFORM TWO-S DISPLAY "R2" END-PERFORM.
       FATAL-P.
           PERFORM
               COMPUTE N = 1 / Z
               DISPLAY "NO-3"
           WHEN EC-SIZE
               DISPLAY "W3"
               EXIT PARAGRAPH
           FINALLY
               DISPLAY "NO-FINALLY-3"
           END-PERFORM
           DISPLAY "NO-AFTER-3".
       NEXT-P.
           DISPLAY "NEXT-P"
           STOP RUN.
       ONE-S SECTION.
       ONE-P.
           PERFORM
               RAISE EXCEPTION EC-USER-A
               DISPLAY "NO-1"
           WHEN EC-USER-A
               DISPLAY "W1"
               EXIT PARAGRAPH
           WHEN COMMON EXCEPTION
               DISPLAY "NO-COMMON-1"
           FINALLY
               DISPLAY "NO-FINALLY-1"
           END-PERFORM
           DISPLAY "NO-AFTER-1".
       TWO-S SECTION.
       TWO-P.
           PERFORM
               RAISE EXCEPTION EC-USER-A
               DISPLAY "NO-2"
           WHEN EC-USER-A
               DISPLAY "W2"
               EXIT SECTION
           FINALLY
               DISPLAY "NO-FINALLY-2"
           END-PERFORM
           DISPLAY "NO-AFTER-2".
       TWO-Q.
           DISPLAY "NO-TWO-Q".
       THREE-S SECTION.
       THREE-P.
           DISPLAY "NO-THREE-P".
