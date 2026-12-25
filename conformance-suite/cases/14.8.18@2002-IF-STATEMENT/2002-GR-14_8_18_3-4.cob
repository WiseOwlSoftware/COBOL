      *>--- conformance-case
      *> id: 2002-GR-14_8_18_3-4
      *> rules: [2002-GR-14.8.18.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.18.3 GR4 (IF statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995). The IF that
      *> has NEXT SENTENCE is Format 2, which has no END-IF
      *> (14.8.18.1): the second ELSE ends it, and the END-IF is the
      *> outer IF's (14.8.18.2 SR2), so the DISPLAY after it is in the
      *> same sentence and is skipped.
      *> "the ELSE phrase, if specified, is ignored": the last IF has
      *> none. Fails if a compiler asks for ELSE after NEXT SENTENCE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXTSEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "START".
           IF A = 1
               IF A = 1 NEXT SENTENCE ELSE DISPLAY "ELSE-TAKEN"
           ELSE
               DISPLAY "OUTER-ELSE"
           END-IF
           DISPLAY "SKIPPED".
           DISPLAY "END".
           IF A = 1 NEXT SENTENCE.
           DISPLAY "NO ELSE".
           STOP RUN.
