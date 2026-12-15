      *>--- conformance-case
      *> id: pb7029-program-name-user-defined-word-85
      *> rules: [1985-SR-VI.3.3.3-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.3.3 SR1, "The program-name must conform to the rules for formation of a user-defined
      *> word." A user-defined word (§1985:IV.4.2.2.1.1 p1) is 1 to 30 characters of letters, digits and hyphens,
      *> neither beginning nor ending with a hyphen. PROGRAM-ID names here: a word of letters, digits and
      *> hyphens (PB7029-PROG-NAME-1), and a word that begins with a digit and holds a letter (7029-NEXT).
      *> The first calls the second by its program-name; each must be reached. Expected: ONE, TWO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7029-PROG-NAME-1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "ONE".
           CALL "7029-NEXT".
           STOP RUN.
       END PROGRAM PB7029-PROG-NAME-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. 7029-NEXT.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "TWO".
           EXIT PROGRAM.
       END PROGRAM 7029-NEXT.
