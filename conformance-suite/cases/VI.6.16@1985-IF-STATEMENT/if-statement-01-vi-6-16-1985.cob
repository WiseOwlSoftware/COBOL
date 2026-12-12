      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_16_2
      *> rules: [1985-FMT-VI.6.16.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.16.2 (THE IF STATEMENT). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF A = 1 THEN
               DISPLAY "YES"
           ELSE
               DISPLAY "NO"
           END-IF.
           IF A = 2 DISPLAY "WRONG-1" END-IF DISPLAY "AFTER END-IF".
           IF A = 2 NEXT SENTENCE ELSE DISPLAY "ELSE-1".
           IF A = 1 NEXT SENTENCE ELSE DISPLAY "WRONG-2".
           IF A = 1 DISPLAY "THEN-2" ELSE NEXT SENTENCE.
           IF A = 2 DISPLAY "WRONG-3" ELSE NEXT SENTENCE.
           IF A = 1 DISPLAY "THEN-3".
           IF A = 1
               IF B = 1
                   DISPLAY "WRONG-4"
               ELSE
                   DISPLAY "INNER ELSE"
           ELSE
               DISPLAY "WRONG-5".
           IF A = 2
               IF B = 2
                   DISPLAY "WRONG-6"
               ELSE
                   DISPLAY "WRONG-7"
               END-IF
           ELSE
               DISPLAY "OUTER ELSE"
           END-IF.
           IF A = 1
               DISPLAY "OUTER"
               IF B = 2
                   NEXT SENTENCE
               ELSE
                   DISPLAY "WRONG-8".
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM IFTEST.
      *>--- test
      *> id: pb5798-if-next-sentence-with-end-if-85
      *> rules: [1985-SR-VI.6.16.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5798. §1985:VI.6.16.3 SR3: "If the END-IF phrase is
      *> specified, the NEXT SENTENCE phrase must not be specified." Both
      *> arms are asked: the first IF has NEXT SENTENCE in its THEN arm,
      *> the second in its ELSE arm, and each is terminated by END-IF, so
      *> each is refused (COBOL7486). The third IF, with NEXT SENTENCE and
      *> no END-IF, is the legal form and draws nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5798IF85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF A = 1 NEXT SENTENCE END-IF
           DISPLAY "SKIPPED".
           IF A = 2 DISPLAY "TWO" ELSE NEXT SENTENCE END-IF
           DISPLAY "SKIPPED".
           IF A = 1 NEXT SENTENCE ELSE DISPLAY "NOT ONE".
           DISPLAY "NEXT".
           STOP RUN.
