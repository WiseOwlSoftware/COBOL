      *>--- conformance-case
      *> id: pb7030_stop_forms_85
      *> rules: [1985-SR-VI.6.24.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.4 GR1 - STOP RUN ends the run unit. §1985:VI.6.24.3
      *> SR2 - in a consecutive sequence of imperative statements within
      *> a sentence STOP RUN is the last: in the sentence IF X = 1
      *> DISPLAY "D" STOP RUN, D shows and then the run unit ends, so
      *> the DISPLAY after the IF never runs; with X 2 (the first IF,
      *> whose condition is false) control goes on to the next sentence.
      *> In IF X = 1 STOP RUN ELSE DISPLAY "E", STOP RUN is the last
      *> statement of its sequence and not of the sentence: legal, and
      *> with X 2 the program displays E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030Z1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A".
           IF X = 1 DISPLAY "NOT REACHED" STOP RUN.
           IF X = 1 STOP RUN ELSE DISPLAY "E".
           DISPLAY "B".
           MOVE 1 TO X.
           IF X = 1 DISPLAY "C" STOP RUN.
           DISPLAY "NOT REACHED".
           STOP RUN.
