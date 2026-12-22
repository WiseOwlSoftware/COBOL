      *>--- conformance-case
      *> id: pb7030_subtract_size_error_forms_85
      *> rules: [1985-FMT-VI.6.26.2, 2014-FMT-14.9.40.1]
      *> accept: [85, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.2 - in each SUBTRACT format the word ON of ON
      *> SIZE ERROR and NOT ON SIZE ERROR is optional (§1985:VI.6.4.2:
      *> a size error leaves the receiver as it was and runs the ON
      *> SIZE ERROR imperative, else the NOT ON SIZE ERROR one).
      *> S is PIC S9 holding -5. Format 1 (FROM): subtracting 9 gives
      *> -14, a size error with ON (F1A) and without (F1B); subtracting
      *> 1 gives -6 and then -7 (F1C, F1D, S ends -7). Format 2
      *> (GIVING): 9 FROM S gives -16, a size error (F2A, F2B, T stays
      *> 0); -1 FROM S gives -6 (F2C, F2D, T -6). Format 3
      *> (CORRESPONDING): X OF G2 is -5, X OF G1 is 9, difference -14,
      *> a size error (F3A, F3B, stays -5); then with X OF G1 1,
      *> -6 and -7 (F3C, F3D, X ends -7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030L1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC S9 VALUE -5.
       01  T PIC S9 VALUE 0.
       01  G1.
           05  X PIC S9 VALUE 9.
       01  G2.
           05  X PIC S9 VALUE -5.
       01  E PIC -9.
       PROCEDURE DIVISION.
       P1.
           SUBTRACT 9 FROM S
               ON SIZE ERROR DISPLAY "F1A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F1A OK"
           END-SUBTRACT.
           SUBTRACT 9 FROM S
               SIZE ERROR DISPLAY "F1B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F1B OK"
           END-SUBTRACT.
           SUBTRACT 1 FROM S
               ON SIZE ERROR DISPLAY "F1C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F1C OK"
           END-SUBTRACT.
           SUBTRACT 1 FROM S
               SIZE ERROR DISPLAY "F1D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F1D OK"
           END-SUBTRACT.
           MOVE S TO E
           DISPLAY "S " E.
           SUBTRACT 9 FROM S GIVING T
               ON SIZE ERROR DISPLAY "F2A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F2A OK"
           END-SUBTRACT.
           SUBTRACT 9 FROM S GIVING T
               SIZE ERROR DISPLAY "F2B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F2B OK"
           END-SUBTRACT.
           MOVE T TO E
           DISPLAY "T " E.
           SUBTRACT -1 FROM S GIVING T
               ON SIZE ERROR DISPLAY "F2C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F2C OK"
           END-SUBTRACT.
           SUBTRACT -1 FROM S GIVING T
               SIZE ERROR DISPLAY "F2D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F2D OK"
           END-SUBTRACT.
           MOVE T TO E
           DISPLAY "T " E.
           SUBTRACT CORRESPONDING G1 FROM G2
               ON SIZE ERROR DISPLAY "F3A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F3A OK"
           END-SUBTRACT.
           SUBTRACT CORR G1 FROM G2
               SIZE ERROR DISPLAY "F3B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F3B OK"
           END-SUBTRACT.
           MOVE X OF G2 TO E
           DISPLAY "X " E.
           MOVE 1 TO X OF G1.
           SUBTRACT CORRESPONDING G1 FROM G2
               ON SIZE ERROR DISPLAY "F3C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F3C OK"
           END-SUBTRACT.
           SUBTRACT CORR G1 FROM G2
               SIZE ERROR DISPLAY "F3D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F3D OK"
           END-SUBTRACT.
           MOVE X OF G2 TO E
           DISPLAY "X " E.
           STOP RUN.
