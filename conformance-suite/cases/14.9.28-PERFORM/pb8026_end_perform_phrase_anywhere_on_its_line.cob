*>--- conformance-case
*> id: pb8026_end_perform_phrase_anywhere_on_its_line
*> rules: [GR-14.9.28.4-14]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL
*> is assumed at the end of imperative-statement-1. Immediately
*> preceding the END PERFORM phrase, there is an implicit POP ALL".
*> The line of the phrase is one of the format saved: free form has no
*> margin R, so the phrase stands at any position of it, and the
*> sequence number area of fixed form "may consist of any character in
*> the computer's coded character set" (§2023:6.3.2). The handlers hold
*> UNTIL EXIT phrases whose first statement is a PERFORM. No exception
*> occurs, so no handler is executed and only imperative-statement-1
*> displays.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8026L.
PROCEDURE DIVISION.
MAIN-PARA.
PERFORM
  DISPLAY "ONE"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           PERFORM UNTIL EXIT
           PERFORM 2 TIMES
           CONTINUE
           END-PERFORM
           EXIT PERFORM
           END-PERFORM
END-PERFORM
DISPLAY "FREE ONE"
*> Across margin R of fixed form, and past it.
PERFORM
  DISPLAY "TWO"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER TWO"
                                                                 END-PERFORM
DISPLAY "FREE TWO"
PERFORM
  DISPLAY "THREE"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER THREE"
                                                                            END-PERFORM
DISPLAY "FREE THREE"
>>SOURCE FORMAT IS FIXED
           PERFORM
             DISPLAY "FOUR"
           WHEN EC-SIZE
       >>SOURCE FORMAT IS FREE
DISPLAY "HANDLER FOUR"
A.         END-PERFORM
      * A comment line of fixed form.
           DISPLAY "FIXED FOUR"
           PERFORM
             DISPLAY "FIVE"
           WHEN EC-SIZE
       >>SOURCE FORMAT IS FREE
DISPLAY "HANDLER FIVE"
AB"C       END-PERFORM
      * A comment line of fixed form.
           DISPLAY "FIXED FIVE"
           PERFORM
             DISPLAY "SIX"
           WHEN EC-SIZE
       >>SOURCE FORMAT IS FREE
DISPLAY "HANDLER SIX"
>>01       END-PERFORM
      * A comment line of fixed form.
           DISPLAY "FIXED SIX"
           PERFORM
             DISPLAY "SEVEN"
           WHEN EC-SIZE
       >>SOURCE FORMAT IS FREE
DISPLAY "HANDLER SEVEN"
*>01       END-PERFORM
      * A comment line of fixed form.
           DISPLAY "FIXED SEVEN"
           STOP RUN.
