      *>--- conformance-case
      *> id: r85_end_program_name_is_a_user_word
      *> rules: [1985-SR-VI.2.4.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.2.4.3 SR1: "The program-name must conform to the
      *> rules for forming a user-defined word."
      *> The control of the refusals r85-end-program-name-digits and
      *> r85-end-program-name-reserved-word: a name of 30 characters,
      *> the longest word, holding letters, digits and interior
      *> hyphens, and a name that begins with a digit, each in the
      *> PROGRAM-ID paragraph and in the end program header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85-ENDS-30-CHARACTERS-A1-B2.
       PROCEDURE DIVISION.
       M.
           DISPLAY "OUTER".
           CALL "9OWN85E".
           DISPLAY "BACK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. 9OWN85E.
       PROCEDURE DIVISION.
       M.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM 9OWN85E.
       END PROGRAM OWN85-ENDS-30-CHARACTERS-A1-B2.
