      *>--- conformance-case
      *> id: r85-if-next-sentence-inside-a-sentence
      *> rules: [1985-GR-VI.6.16.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.16.4 GR2b and GR2e: with the NEXT SENTENCE phrase
      *> "control passes to the next executable sentence. This has the
      *> effect of causing a transfer of control to an implicit
      *> CONTINUE statement immediately preceding the next separator
      *> period."
      *> In each sentence a DISPLAY statement stands between the end of
      *> the IF statement and the period. It is not executed: control
      *> goes to the next sentence, not to the end of the IF statement.
      *> In the first sentence NEXT SENTENCE stands instead of
      *> statement-1 and the condition is true, in the second it stands
      *> after ELSE and the condition is false.
      *> GR2a and GR2c: "If a procedure branching or conditional
      *> statement is executed which causes an explicit transfer of
      *> control, control is explicitly transferred in accordance with
      *> the rules of that statement." A GO TO statement in statement-1
      *> leaves the IF statement and its sentence for P2, and one in
      *> statement-2 leaves for P3: neither W7 nor W9 shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85IFNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF A = 1
               IF B = 1 NEXT SENTENCE ELSE DISPLAY "W1"
           ELSE DISPLAY "W2"
           END-IF
           DISPLAY "W3".
           DISPLAY "SENTENCE 2".
           IF A = 1
               IF B = 2 DISPLAY "W4" ELSE NEXT SENTENCE
           ELSE DISPLAY "W5"
           END-IF
           DISPLAY "W6".
           DISPLAY "SENTENCE 4".
           IF A = 1 GO TO P2 END-IF
           DISPLAY "W7".
       P2.
           IF A = 2 DISPLAY "W8"
           ELSE DISPLAY "E" GO TO P3
           END-IF
           DISPLAY "W9".
       P3.
           DISPLAY "P3".
           STOP RUN.
