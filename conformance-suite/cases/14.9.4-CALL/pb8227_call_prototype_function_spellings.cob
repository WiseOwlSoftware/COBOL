      *>--- conformance-case
      *> id: pb8227_call_prototype_function_spellings
      *> rules: [SR-14.9.4.3-3, 2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8227. The control of the refusals: the operand of the
      *> program-prototype CALL is identifier-4, which SR3 does
      *> not name, so each function-identifier is passed: BY CONTENT
      *> written, with no phrase of its own (BY CONTENT is assumed,
      *> §2023:14.9.4.4 GR9 a)2) and with the word FUNCTION omitted.
      *> Expected, from abcd: REVERSE gives dcba, UPPER-CASE ABCD.
      *>   1  X BY CONTENT, then REVERSE       -> [abcd] [dcba]
      *>   2  REVERSE without FUNCTION, UPPER  -> [dcba] [ABCD]
      *>   X is unchanged                      -> [abcd]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION REVERSE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB8227CS" AS NESTED USING BY CONTENT X
               FUNCTION REVERSE (X).
           CALL "PB8227CS" AS NESTED USING BY CONTENT REVERSE (X)
               FUNCTION UPPER-CASE (X).
           DISPLAY "[" X "]".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A B.
       SUB-PARA.
           DISPLAY "[" A "] [" B "]".
           MOVE "ZZZZ" TO A.
           GOBACK.
       END PROGRAM PB8227CS.
       END PROGRAM PB8227C.
