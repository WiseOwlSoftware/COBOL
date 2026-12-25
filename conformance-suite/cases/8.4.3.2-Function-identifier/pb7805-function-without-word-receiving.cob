      *>--- conformance-case
      *> id: pb7805-function-without-word-receiving
      *> rules: [SR-8.4.3.2.3-1, 2002-SR-8.4.2.2.2-1,
      *>    2014-SR-8.4.2.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7805-function-without-word-receiving-control
      *> source-format: fixed
      *>---
      *> ISO SR1 of the function-identifier (2002 and 2014 8.4.2.2.2,
      *> 2023 8.4.3.2.3): "A function-identifier shall not be specified
      *> as a receiving operand." UPPER-CASE (A) is one: the ALL phrase
      *> in the REPOSITORY paragraph lets the word FUNCTION be omitted
      *> (SR2). It is a sending operand in
      *> pb7805_function_without_word_sending.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7805FR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "abc".
       01 T PIC X(3).
       PROCEDURE DIVISION.
<<         MOVE "X" TO UPPER-CASE (A)
           DISPLAY A " " T
           STOP RUN.
       END PROGRAM PB7805FR.
