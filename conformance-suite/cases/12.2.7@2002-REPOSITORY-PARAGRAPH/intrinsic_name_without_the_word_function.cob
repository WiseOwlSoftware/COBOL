      *>--- conformance-case
      *> id: intrinsic_name_without_the_word_function
      *> rules: [2002-GR-12.2.7.3-13, 2014-GR-12.3.7.3-13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.3 GR13: "Within the scope of the containing
      *> environment division, intrinsic-function-name-1 may be
      *> specified in a function-identifier without being preceded by
      *> the word FUNCTION."
      *> The REPOSITORY paragraph names MAX, MOD and REVERSE. Each is
      *> written without the word in the program, and MAX in the
      *> contained program, to which the paragraph applies and which
      *> has no environment division of its own. "May" leaves the word
      *> allowed: MAX is written with it too. LENGTH is not named in
      *> the paragraph and keeps the word.
      *> MAX (7 12 9) is 12, MOD (17 5) is 2, REVERSE of ABC is CBA,
      *> and MAX of the contained program's 3 and 8 is 8. A program
      *> refused where the word is missing fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOFUNCW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION MAX MOD INTRINSIC
           FUNCTION REVERSE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 7.
       01 B PIC 99 VALUE 12.
       01 C PIC 99 VALUE 9.
       01 N PIC 99.
       01 N-E PIC Z9.
       01 T PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N = MAX (A B C)
           MOVE N TO N-E
           DISPLAY "MAX " N-E
           COMPUTE N = FUNCTION MAX (A B C)
           MOVE N TO N-E
           DISPLAY "FUNCTION MAX " N-E
           COMPUTE N = MOD (17 5)
           MOVE N TO N-E
           DISPLAY "MOD " N-E
           MOVE REVERSE ("ABC") TO T
           DISPLAY "REVERSE " T
           IF FUNCTION LENGTH (REVERSE (T)) = 3
               DISPLAY "IN AN ARGUMENT"
           ELSE
               DISPLAY "LENGTH WRONG"
           END-IF
           CALL "NOFUNCI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOFUNCI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 3.
       01 E PIC 9 VALUE 8.
       01 M PIC 9.
       01 M-E PIC Z9.
       PROCEDURE DIVISION.
       INNER-PARA.
           COMPUTE M = MAX (D E)
           MOVE M TO M-E
           DISPLAY "CONTAINED MAX " M-E.
       END PROGRAM NOFUNCI.
       END PROGRAM NOFUNCW.
