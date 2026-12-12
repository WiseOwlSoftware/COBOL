      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XII_2_4-5
      *> rules: [1985-GR-XII.2.4-5]
      *> accept: [85]
      *> files: [LIBA.cpy]
      *>---
      *> §1985:XII.2.4 GR5 (THE COPY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected); run with its library texts
      *> (drafts-85n, kb/Work PB5067) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYTST.
      * LIBRARY TEXT LIBA (REFERENCE FORMAT) HOLDS THIS ONE LINE:
      *        DISPLAY "ONE", "TWO" "ONE".
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           COPY LIBA REPLACING =="ONE" "TWO"== BY =="AB"==
               "ONE" BY "CD".
           EXIT PROGRAM.
       END PROGRAM CPYTST.
      *>--- test
      *> id: pb5470-copy-star-greater-is-a-text-word
      *> rules: [1985-GR-XII.2.4-5, 1985-GR-XII.2.4-6]
      *> accept: [85]
      *> files: [PB5470LB.cpy, PB5470LC.cpy]
      *>---
      *> kb/Work PB5470 - COBOL-85 has no floating comment indicator, so
      *> *> is an ordinary text-word (§1985:III, "Text-word": "Any other
      *> sequence of contiguous COBOL characters except comment lines
      *> and the word 'COPY'"), in library text and in pseudo-text
      *> alike: GR6 of §1985:XII.2.4 reads "the sequence of text words
      *> in the library text, if any, and in pseudo-text-1" as "determined
      *> by the rules for reference format" (cite.py --check: OK).
      * LIBRARY TEXT PB5470LB IS:   DISPLAY "3" *> "Z".
      * LIBRARY TEXT PB5470LC IS:   DISPLAY "1" *> J.
      * THE FIRST COPY REMOVES THE TEXT-WORDS *> "Z"; THE SECOND
      * MATCHES THE FOUR TEXT-WORDS DISPLAY "1" *> J. BEFORE, THE
      * *> WAS A COMMENT: COBOL0900, AND THE PSEUDO-TEXT LOST ITS END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5470A.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           COPY PB5470LB REPLACING ==*> "Z"== BY == ==.
           COPY PB5470LC REPLACING ==DISPLAY "1" *> J== BY
               ==DISPLAY "2"==.
           EXIT PROGRAM.
       END PROGRAM PB5470A.
