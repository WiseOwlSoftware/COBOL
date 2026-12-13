      *>--- conformance-case
      *> id: pb7030_exit_only_sentence_85
      *> rules: [1985-SR-VI.6.14.3-1, 1985-GR-VI.6.14.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.14.3 SR1 - EXIT appears in a sentence by itself and
      *> is the only sentence in its paragraph (P-EXIT, P-EXIT-2).
      *> §1985:VI.6.14.4 GR1 - it only gives a procedure-name to a
      *> point in the program and has no other effect: L1 PERFORM P-WORK
      *> THRU P-EXIT runs P-WORK then falls through the EXIT paragraph
      *> and returns; L2 shows control continuing past P-EXIT-2 into
      *> the next paragraph when it is reached by falling through.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030R1.
       PROCEDURE DIVISION.
       P-MAIN.
           PERFORM P-WORK THRU P-EXIT.
           DISPLAY "L1 AFTER PERFORM".
           GO TO P-FALL.
       P-WORK.
           DISPLAY "L1 WORK".
       P-EXIT.
           EXIT.
       P-FALL.
           DISPLAY "L2 BEFORE EXIT".
       P-EXIT-2.
           EXIT.
       P-NEXT.
           DISPLAY "L2 AFTER EXIT".
           STOP RUN.
