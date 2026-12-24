      *>--- conformance-case
      *> id: pb8564_end_perform_phrase_before_others
      *> rules: [GR-14.9.28.4-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.4 GR14: "Immediately preceding the END PERFORM
      *> phrase, there is an implicit POP ALL". Each handler specifies
      *> free form, in which its phrase and other lines that hold
      *> END-PERFORM are comments. One PERFORM is the
      *> imperative-statement-1 of another, so the sentence holds the
      *> phrases of both, and which line is the phrase of the inner one
      *> shows only at the text after it. No exception occurs, so no
      *> handler is executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8564E.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
           PERFORM
           DISPLAY "ONE"
           WHEN EC-SIZE
       >>SOURCE FORMAT IS FREE
DISPLAY "HANDLER ONE"
*>08       END-PERFORM
           WHEN EC-DATA
       >>SOURCE FORMAT IS FREE
CONTINUE
*>01       DISPLAY "REMARK" END-PERFORM
*>02       DISPLAY "REMARK" END-PERFORM
DISPLAY "HANDLER TWO"
*>15       END-PERFORM
           DISPLAY "FIXED ONE".
      * A comment before the phrase of the inner PERFORM too, and a
      * PERFORM after the phrase of the outer one.
           PERFORM
           PERFORM
*>02       DISPLAY "TWO"
           WHEN EC-SIZE
       >>SOURCE FORMAT IS FREE
DISPLAY "HANDLER ONE"
*>01       END-PERFORM
CONTINUE
DISPLAY "HANDLER ONE AGAIN"
*>09       END-PERFORM
           WHEN EC-DATA
       >>SOURCE FORMAT IS FREE
*>02       END-PERFORM
*>03       END-PERFORM
DISPLAY "HANDLER TWO"
*>15       END-PERFORM
*>16       PERFORM 2 TIMES DISPLAY "LOOP" END-PERFORM
           DISPLAY "FIXED TWO".
           STOP RUN.
