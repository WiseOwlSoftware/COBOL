      *>--- conformance-case
      *> id: sequence_of_the_alphabet_the_clause_names_85
      *> rules: [1985-GR-VI.4.4.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.4 GR5: "If the PROGRAM COLLATING SEQUENCE clause
      *> is specified, the program collating sequence is the collating
      *> sequence associated with alphabet-name-1 specified in that
      *> clause." The clause names AL-2, the second of three alphabets.
      *> In ascending order AL-1 has A, B, C, AL-2 has C, B, A and AL-3
      *> has B, A, C: C is less than B, and B less than A, in AL-2
      *> alone.
      *> Fails if the first alphabet is taken (NO and NO) or the last
      *> (NO and YES).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQNAMED.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL-2.
       SPECIAL-NAMES.
           ALPHABET AL-1 IS "A" "B" "C"
           ALPHABET AL-2 IS "C" "B" "A"
           ALPHABET AL-3 IS "B" "A" "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X-A PIC X VALUE "A".
       01  X-B PIC X VALUE "B".
       01  X-C PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X-C < X-B DISPLAY "C BEFORE B YES"
           ELSE DISPLAY "C BEFORE B NO".
           IF X-B < X-A DISPLAY "B BEFORE A YES"
           ELSE DISPLAY "B BEFORE A NO".
           STOP RUN.
