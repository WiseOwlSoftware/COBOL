      *>--- conformance-case
      *> id: pb7982_figurative_program_names_2002
      *> rules: [SR-14.9.4.3-2, SR-14.9.4.3-15,
      *>     SR-14.9.5.3-2, SR-8.4.3.13.3-2,
      *>     SR-8.3.3.6.3-1, 2014-SR-14.9.4.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7982. A figurative constant where literal-1 names a
      *> program from COBOL-2002: CALL ... AS NESTED, ADDRESS OF
      *> PROGRAM, CALL and CANCEL of ZERO, which is the one character 0
      *> and so the program that PROGRAM-ID ... AS "0" externalizes,
      *> and ALL of a national literal and of a constant-name
      *> (§2023:8.3.3.6.3 SR1 and SR2, §2023:8.3.3.6.4 GR3). The digit
      *> each called program shows is the count of its calls; CANCEL
      *> ZERO starts that of the program 0 again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7982C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NAME-E CONSTANT AS "PB7982E".
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           CALL ALL "PB7982D" AS NESTED.
           CALL ALL N"PB7982D".
           CALL ALL NAME-E.
           SET PP TO ADDRESS OF PROGRAM ALL "PB7982E".
           CALL PP.
           CALL ZERO.
           CALL ALL ZEROS.
           CANCEL ZERO.
           CALL "0".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7982D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO K.
           DISPLAY "D" K.
           EXIT PROGRAM.
       END PROGRAM PB7982D.
       END PROGRAM PB7982C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7982E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO K.
           DISPLAY "E" K.
           EXIT PROGRAM.
       END PROGRAM PB7982E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7982F AS "0".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO K.
           DISPLAY "F" K.
           EXIT PROGRAM.
       END PROGRAM PB7982F.
