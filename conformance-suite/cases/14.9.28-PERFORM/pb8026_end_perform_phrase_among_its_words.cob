*>--- conformance-case
*> id: pb8026_end_perform_phrase_among_its_words
*> rules: [GR-14.9.28.4-14]
*> accept: {from: 2023}
*> files: [PB8026W.cpy, PB8026S.cpy]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL
*> is assumed at the end of imperative-statement-1. Immediately
*> preceding the END PERFORM phrase, there is an implicit POP ALL".
*> Each handler below specifies fixed form, and the END PERFORM phrase
*> of its statement stands in free form at position 1, the format saved
*> at the end of imperative-statement-1. Before the phrase the word
*> stands where it is none: in a literal and a comment, in the false
*> path of an IF directive and as the end of a nested PERFORM, of the
*> source text and of library text. No exception occurs, so no handler
*> is executed and only imperative-statement-1 displays.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8026W.
PROCEDURE DIVISION.
MAIN-PARA.
PERFORM 2 TIMES
  CONTINUE
END-PERFORM
PERFORM
  DISPLAY "ONE"
WHEN EC-SIZE
  DISPLAY "SEE END-PERFORM"
  DISPLAY
"SEE IT END-PERFORM"
*> SEE END-PERFORM
  CONTINUE *> BEFORE END-PERFORM
>>IF 1 = 2
END-PERFORM
>>END-IF
  PERFORM 2 TIMES
    CONTINUE
  END-PERFORM
>>SOURCE FORMAT IS FIXED
           DISPLAY "SEE END-PERFORM"
      * SEE END-PERFORM
           PERFORM 2 TIMES
               CONTINUE
           END-PERFORM
END-PERFORM
DISPLAY "FREE ONE"
PERFORM
  DISPLAY "TWO"
WHEN EC-SIZE
COPY PB8026W.
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER TWO"
END-PERFORM
DISPLAY "FREE TWO"
*> Imperative-statement-1 in library text, after another END-PERFORM of
*> the text that holds the phrase.
PERFORM
  COPY PB8026S.
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER THREE"
END-PERFORM
DISPLAY "FREE THREE"
*> A statement that ends the imperative-statement-1 of another, whose
*> own phrase is indented.
PERFORM
  PERFORM
    DISPLAY "FOUR"
  WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER FOUR"
END-PERFORM
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER FIVE"
   END-PERFORM
DISPLAY "FREE FOUR"
>>SOURCE FORMAT IS FIXED
000100     PERFORM
000200         DISPLAY "FIVE"
000300     WHEN EC-SIZE
000400         DISPLAY "HANDLER SIX"
000500     END-PERFORM
      * A comment line of fixed form.
000600     DISPLAY "FIXED"
           STOP RUN.
