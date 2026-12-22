      *>--- conformance-case
      *> id: pb7805_function_without_word_sending
      *> rules: [SR-8.4.3.2.3-1, 2002-SR-8.4.2.2.2-1,
      *>    2014-SR-8.4.2.2.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO SR1 and SR2 of the function-identifier (2002 and 2014
      *> 8.4.2.2.2, 2023 8.4.3.2.3): the word FUNCTION may be omitted
      *> where the REPOSITORY paragraph says ALL INTRINSIC, and the
      *> function-identifier is a sending operand here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7805FS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 T PIC X(3).
       PROCEDURE DIVISION.
           MOVE UPPER-CASE (A) TO T
           DISPLAY T
           STOP RUN.
       END PROGRAM PB7805FS.
