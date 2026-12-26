      *>--- conformance-case
      *> id: pb8564_end_perform_phrase_among_several_such_lines
      *> rules: [GR-14.9.28.4-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL
      *> is assumed at the end of imperative-statement-1. Immediately
      *> preceding the END PERFORM phrase, there is an implicit POP ALL".
      *> One sentence holds several lines that are END-PERFORM in fixed
      *> form, the format saved, and something else in free form, which
      *> the handler specifies. Only one of them leaves the rest of the
      *> sentence legal text.
      *> ONE: the first such line is the phrase, and the second is a
      *> comment of the free form that the text after the phrase
      *> specifies. Fails if the last such line of the sentence is taken
      *> for the phrase: the lines around it are no fixed-form lines.
      *> TWO: the first such line is an inline PERFORM of the free-form
      *> handler, where the EXIT of its sequence number area would make
      *> it an EXIT PERFORM statement and the phrase. Fails if a line
      *> that holds END-PERFORM in both formats is taken for the phrase
      *> at once.
      *> No exception occurs, so only the imperative-statement-1 of each
      *> PERFORM and the statements after it display.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8564S.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
             DISPLAY "ONE"
           WHEN EC-SIZE
       >>SOURCE FORMAT IS FREE
DISPLAY "HANDLER ONE"
*>01       END-PERFORM
       >>SOURCE FORMAT IS FREE
>>PUSH SOURCE
*>         END-PERFORM
DISPLAY "FREE ONE"
>>POP SOURCE
PERFORM
  DISPLAY "TWO"
WHEN EC-SIZE
>>SOURCE FORMAT IS FIXED
EXIT       PERFORM 2 TIMES CONTINUE END-PERFORM
      * A comment line of fixed form.
000100     DISPLAY "HANDLER TWO"
END-PERFORM
DISPLAY "FREE TWO"
STOP RUN.
