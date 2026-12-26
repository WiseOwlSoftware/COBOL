*>--- conformance-case
*> id: pb8341_end_perform_phrase_that_replacing_writes
*> rules: [GR-14.9.28.4-14]
*> accept: {from: 2023}
*> files: [PB8341H.cpy]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL
*> is assumed at the end of imperative-statement-1. Immediately
*> preceding the END PERFORM phrase, there is an implicit POP ALL".
*> The phrase is one of the source text that text manipulation gives
*> (§2023:7.2.1), so the POP ALL stands before the text that a REPLACE
*> statement or a REPLACING phrase replaces by END-PERFORM, and that
*> text is read in free form, the format saved at the end of
*> imperative-statement-1, though the handler specified fixed form.
*> Fails if the implicit POP ALL is placed only before a phrase that
*> the source text spells: each such line is refused in fixed form.
*> No exception occurs, so only imperative-statement-1 displays.
*> ONE replaces one text-word, TWO three text-words on three lines,
*> THREE the leading characters of a text-word, FOUR a text-word of
*> library text whose COPY statement stands in the handler; FIVE spells
*> the phrase, with no REPLACE statement in force.
REPLACE ==ENDPERF== BY ==END-PERFORM==
        ==CLOSE THE PERFORM== BY ==END-PERFORM==
        LEADING ==FIN-== BY ==END-==.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8341R.
PROCEDURE DIVISION.
MAIN-PARA.
PERFORM
  DISPLAY "ONE"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER ONE"
ENDPERF
DISPLAY "FREE ONE"
PERFORM
  DISPLAY "TWO"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER TWO"
CLOSE
  THE
    PERFORM
DISPLAY "FREE TWO"
PERFORM
  DISPLAY "THREE"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER THREE"
FIN-PERFORM
DISPLAY "FREE THREE"
PERFORM
  DISPLAY "FOUR"
WHEN EC-SIZE
COPY PB8341H REPLACING ==PHRASE== BY ==END-PERFORM==.
DISPLAY "FREE FOUR"
REPLACE OFF.
PERFORM
  DISPLAY "FIVE"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
           DISPLAY "HANDLER FIVE"
END-PERFORM
DISPLAY "FREE FIVE"
STOP RUN.
