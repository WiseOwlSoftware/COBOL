      *>--- conformance-case
      *> id: pb8144_call_argument_function_held
      *> rules: [GR-14.9.4.4-3, GR-14.6.4-7, GR-14.2.3-9,
      *>    GR-14.2.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8144 - the arguments of a CALL statement are
      *> evaluated at its beginning (§2023:14.9.4.4 GR3a), from left to
      *> right (§2023:14.6.4 GR7), so a function-identifier before a
      *> user-defined function that changes its argument has the value
      *> from before the change. PB8144CF adds 1 to A, sets T to 1 and
      *> S to ZZZZ, and returns 7. Before each CALL statement A is 4, T
      *> is 18 nines and S is ABCD. In the order displayed:
      *>   ABS (A), BY CONTENT and then BY VALUE: 4 (not 5)
      *>   INTEGER-PART of T * T * T / 10 ** 51, whose product has 54
      *>   digits: 999 (not 0)
      *>   MAX (A, 1): 4
      *>   A + 1: 5 (not 6)
      *>   LOWER-CASE (S): abcd (not zzzz)
      *> A compiler that has no crossing for the value it held does not
      *> translate the program.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8144CF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A IS EXTERNAL PIC 9(4).
       01 T IS EXTERNAL PIC 9(18).
       01 S IS EXTERNAL PIC X(4).
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 1 TO A.
           MOVE 1 TO T.
           MOVE "ZZZZ" TO S.
           MOVE 7 TO L-R.
           GOBACK.
       END FUNCTION PB8144CF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8144C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8144CF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A IS EXTERNAL PIC 9(4).
       01 T IS EXTERNAL PIC 9(18).
       01 S IS EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 4 TO A.
           MOVE 999999999999999999 TO T.
           MOVE "ABCD" TO S.
           CALL "PB8144N" AS NESTED USING BY CONTENT
               FUNCTION ABS (A) FUNCTION PB8144CF (A).
           MOVE 4 TO A.
           MOVE 999999999999999999 TO T.
           MOVE "ABCD" TO S.
           CALL "PB8144V" AS NESTED USING BY VALUE
               FUNCTION ABS (A) FUNCTION PB8144CF (A).
           MOVE 4 TO A.
           MOVE 999999999999999999 TO T.
           MOVE "ABCD" TO S.
           CALL "PB8144V" AS NESTED USING BY VALUE
               FUNCTION INTEGER-PART (T * T * T / 10 ** 51)
               FUNCTION PB8144CF (A).
           MOVE 4 TO A.
           MOVE 999999999999999999 TO T.
           MOVE "ABCD" TO S.
           CALL "PB8144N" AS NESTED USING BY CONTENT
               FUNCTION MAX (A, 1) FUNCTION PB8144CF (A).
           MOVE 4 TO A.
           MOVE 999999999999999999 TO T.
           MOVE "ABCD" TO S.
           CALL "PB8144N" AS NESTED USING BY CONTENT
               A + 1 FUNCTION PB8144CF (A).
           MOVE 4 TO A.
           MOVE 999999999999999999 TO T.
           MOVE "ABCD" TO S.
           CALL "PB8144S" AS NESTED USING BY CONTENT
               FUNCTION LOWER-CASE (S) FUNCTION PB8144CF (A).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8144N COMMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZZ9.
       01 F PIC ZZZ9.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 Y PIC 9(4).
       PROCEDURE DIVISION USING X Y.
       P.
           MOVE Y TO F.
           MOVE X TO E.
           DISPLAY "CONTENT " E " " F.
           GOBACK.
       END PROGRAM PB8144N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8144V COMMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZZ9.
       01 F PIC ZZZ9.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 Y PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE X Y.
       P.
           MOVE Y TO F.
           MOVE X TO E.
           DISPLAY "VALUE " E " " F.
           GOBACK.
       END PROGRAM PB8144V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8144S COMMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZZ9.
       01 F PIC ZZZ9.
       LINKAGE SECTION.
       01 X PIC X(4).
       01 Y PIC 9(4).
       PROCEDURE DIVISION USING X Y.
       P.
           MOVE Y TO F.
           DISPLAY "TEXT [" X "] " F.
           GOBACK.
       END PROGRAM PB8144S.
       END PROGRAM PB8144C.
