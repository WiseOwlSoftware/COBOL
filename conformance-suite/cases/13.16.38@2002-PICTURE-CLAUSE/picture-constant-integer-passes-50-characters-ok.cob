      *>--- conformance-case
      *> id: picture-constant-integer-passes-50-characters-ok
      *> rules: [2002-SR-13.16.38.2-7, 2002-SR-13.16.38.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of picture-constant-integer-passes-50-characters:
      *> with 44 X after X(333) the string has 50 characters, the
      *> maximum (§2002:13.16.38.2 SR4). The item has 333 + 44 = 377
      *> characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICC50.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N CONSTANT AS 333.
       01  A PIC X(N)XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       01  LEN-A PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (A) TO LEN-A
           DISPLAY LEN-A
           STOP RUN.
