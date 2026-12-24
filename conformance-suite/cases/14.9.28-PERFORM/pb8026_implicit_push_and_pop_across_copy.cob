      *>--- conformance-case
      *> id: pb8026_implicit_push_and_pop_across_copy
      *> rules: [GR-14.9.28.4-14, GR-7.3.4-3]
      *> accept: {from: 2023}
      *> files: [PB8026E.cpy, PB8026I.cpy]
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL
      *> is assumed at the end of imperative-statement-1. Immediately
      *> preceding the END PERFORM phrase, there is an implicit POP ALL". ALL is the SOURCE FORMAT directive too
      *> (§2023:7.3.22.4 GR2). The first END-PERFORM stands in library text and
      *> the second PERFORM begins in library text: each is read in fixed
      *> form, the format saved at the end of imperative-statement-1, though
      *> its handler specified free form.
      *> Fails if the implicit POP ALL before END-PERFORM restores
      *> nothing: the comment line after it is read in free form and
      *> the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8026F.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               DISPLAY "ONE"
           WHEN EC-USER-S23
       >>SOURCE FORMAT IS FREE
DISPLAY "HANDLER ONE"
COPY PB8026E.
       >>SOURCE FORMAT IS FIXED
           COPY PB8026I.
           WHEN EC-USER-S23
       >>SOURCE FORMAT IS FREE
DISPLAY "HANDLER TWO"
           END-PERFORM
      * A comment line of fixed form.
000400     DISPLAY "FIXED"
           STOP RUN.
