      *>--- conformance-case
      *> id: pb7982-program-address-all-boolean
      *> rules: [SR-8.4.3.13.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7982. ALL of a boolean literal is of class boolean,
      *> not "an alphanumeric or national literal whose length is not
      *> zero" (§2023:8.4.3.13.3 SR2). ALL "PB7982E" is one
      *> (pb7982_figurative_program_names_2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7982S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM ALL B"1".
           STOP RUN.
