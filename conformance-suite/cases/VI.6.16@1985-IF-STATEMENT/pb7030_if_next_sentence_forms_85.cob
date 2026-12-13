      *>--- conformance-case
      *> id: pb7030_if_next_sentence_forms_85
      *> rules: [1985-SR-VI.6.16.3-1, 1985-SR-VI.6.16.3-2,
      *>     1985-SR-VI.6.16.3-3, 1985-GR-VI.6.16.4-2,
      *>     1985-FMT-VI.6.16.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.16.4 GR2, A is 1 throughout. L1 (true, NEXT
      *> SENTENCE instead of statement-1): the ELSE phrase is ignored
      *> and control passes to the next sentence (GR2b), so L1 BAD does
      *> not show. L2 (false, ELSE NEXT SENTENCE): statement-1 is
      *> ignored and control passes to the next sentence (GR2e). L3
      *> (SR2: ELSE NEXT SENTENCE omitted before the period): true runs
      *> statement-1 (GR2a), false runs nothing (GR2d). L5 (true with an
      *> ELSE): the ELSE is ignored (GR2a). L6 (false with an ELSE):
      *> statement-2 runs (GR2c).
      *> SR1 - statement-1 may be a conditional statement preceded by an
      *> imperative one (L4: MOVE 5 TO S, then ADD 9 TO S, whose ON
      *> SIZE ERROR phrase is ended by END-ADD: 5 + 9 overflows PIC 9,
      *> so the phrase runs, S stays 5 and the ELSE branch does not).
      *> SR3 - NEXT SENTENCE is used here without END-IF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030Q1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  S PIC 9 VALUE 0.
       01  SA PIC X.
       PROCEDURE DIVISION.
       P1.
           IF A = 1 NEXT SENTENCE ELSE DISPLAY "L1 BAD".
           DISPLAY "L1 NEXT SENTENCE".
           IF A = 2 DISPLAY "L2 BAD" ELSE NEXT SENTENCE.
           DISPLAY "L2 ELSE NEXT SENTENCE".
           IF A = 1 DISPLAY "L3 TRUE".
           IF A = 2 DISPLAY "L3 BAD".
           IF A = 1
               MOVE 5 TO S
               ADD 9 TO S
                   ON SIZE ERROR DISPLAY "L4 SIZE ERROR"
               END-ADD
           ELSE
               DISPLAY "L4 BAD".
           MOVE S TO SA
           DISPLAY "L4 S " SA.
           IF A = 1 DISPLAY "L5 THEN" ELSE DISPLAY "L5 BAD".
           IF A = 2 DISPLAY "L6 BAD" ELSE DISPLAY "L6 ELSE".
           STOP RUN.
