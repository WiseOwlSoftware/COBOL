      *>--- conformance-case
      *> id: replace-match-at-the-last-word-85
      *> rules: [1985-GR-XII.3.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.4 GR6f: "The comparison operation continues until
      *> the rightmost text word in the source program text which is
      *> within the scope of the REPLACE statement has either
      *> participated in a match or been considered as a leftmost
      *> source program text word and participated in a complete
      *> comparison cycle." The program has no END PROGRAM header, so
      *> the period after LAST-WORDS is its rightmost text word, and it
      *> participates in the match of a pseudo-text-1 of two text
      *> words. The two statements in their place show END and stop the
      *> run. A compiler that ends the comparison one text word early
      *> leaves LAST-WORDS in the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLLAST.
       PROCEDURE DIVISION.
           REPLACE ==LAST-WORDS.== BY ==DISPLAY "END". STOP RUN.==.
       M-P.
           DISPLAY "FIRST".
           LAST-WORDS.
