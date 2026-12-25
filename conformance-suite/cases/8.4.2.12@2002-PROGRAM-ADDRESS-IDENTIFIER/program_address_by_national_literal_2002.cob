      *>--- conformance-case
      *> id: program_address_by_national_literal_2002
      *> rules: [2002-SR-8.4.2.12.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.12.2 SR2: "Literal-1 shall be an alphanumeric or
      *> national literal." The national literal names the program that
      *> CALL PP then calls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADNATM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM N"PADNATS".
           CALL PP.
           DISPLAY "BACK".
           STOP RUN.
       END PROGRAM PADNATM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADNATS.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN PADNATS".
           EXIT PROGRAM.
       END PROGRAM PADNATS.
