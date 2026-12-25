      *>--- conformance-case
      *> id: pb7029-computer-paragraph-forms-85
      *> rules: [1985-FMT-VI.4.3.2, 1985-FMT-VI.4.4.2,
      *>    1985-FMT-XV.2.1.2, 1985-FMT-XVI.2.2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.3.2 (THE SOURCE-COMPUTER PARAGRAPH), SOURCE-COMPUTER. computer-name [ [WITH] DEBUGGING
      *> MODE ], and §1985:VI.4.4.2 (THE OBJECT-COMPUTER PARAGRAPH), OBJECT-COMPUTER. computer-name
      *> [ MEMORY SIZE integer { WORDS | CHARACTERS | MODULES } ] [ [PROGRAM] COLLATING SEQUENCE IS
      *> alphabet-name ], with WITH, SIZE, PROGRAM, COLLATING and IS optional. Two programs in one
      *> source, so that a word is written in one and left out in the other: FORMA writes WITH DEBUGGING
      *> MODE after SOURCE-COMPUTER and gives the object computer a MEMORY SIZE in CHARACTERS and
      *> PROGRAM SEQUENCE (COLLATING left out); FORMB leaves WITH out and writes COLLATING SEQUENCE
      *> (PROGRAM left out) after a MEMORY SIZE in WORDS. The alphabet each names is ALPHABET ... IS NATIVE, the native
      *> collating sequence (§1985:VI.4.5.4 GR4b), and neither program compares by it. Expected: FORMA shows "A", then calls FORMB, which shows "B".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FORMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER MEMORY SIZE 65536 CHARACTERS
           PROGRAM SEQUENCE IS AL1.
       SPECIAL-NAMES.
           ALPHABET AL1 IS NATIVE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A".
           CALL "FORMB".
           STOP RUN.
       END PROGRAM FORMA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FORMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER MEMORY SIZE 65536 WORDS
           COLLATING SEQUENCE IS AL2.
       SPECIAL-NAMES.
           ALPHABET AL2 IS NATIVE.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "B".
           EXIT PROGRAM.
       END PROGRAM FORMB.
