      *>--- conformance-case
      *> id: pb8144_held_function_group_and_text_formals
      *> rules: [GR-14.2.3-9, DOC-A.1-92]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8144 - a numeric function's value that a later
      *> argument's activation leaves held crosses as it does unheld:
      *> into a group formal its digits, into an alphanumeric one the
      *> MOVE of the function (DOC-A.1-92). PB8144DF adds 1 to A and
      *> returns 7; the value is ABS (4). The first call of each pair
      *> has nothing to hold.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8144DF.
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
       END FUNCTION PB8144DF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8144D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8144DF.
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
           CALL "PB8144G" AS NESTED USING BY CONTENT
               FUNCTION ABS (A) 7.
           MOVE 4 TO A.
           MOVE 999999999999999999 TO T.
           MOVE "ABCD" TO S.
           CALL "PB8144G" AS NESTED USING BY CONTENT
               FUNCTION ABS (A) FUNCTION PB8144DF (A).
           MOVE 4 TO A.
           MOVE 999999999999999999 TO T.
           MOVE "ABCD" TO S.
           CALL "PB8144S" AS NESTED USING BY CONTENT
               FUNCTION ABS (A) 7.
           MOVE 4 TO A.
           MOVE 999999999999999999 TO T.
           MOVE "ABCD" TO S.
           CALL "PB8144S" AS NESTED USING BY CONTENT
               FUNCTION ABS (A) FUNCTION PB8144DF (A).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8144G COMMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZZ9.
       01 F PIC ZZZ9.
       LINKAGE SECTION.
       01 X.
          05 X1 PIC X(6).
       01 Y PIC 9(4).
       PROCEDURE DIVISION USING X Y.
       P.
           MOVE Y TO F.
           DISPLAY "GROUP [" X "] " F.
           GOBACK.
       END PROGRAM PB8144G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8144S COMMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZZ9.
       01 F PIC ZZZ9.
       LINKAGE SECTION.
       01 X PIC X(6).
       01 Y PIC 9(4).
       PROCEDURE DIVISION USING X Y.
       P.
           MOVE Y TO F.
           DISPLAY "TEXT [" X "] " F.
           GOBACK.
       END PROGRAM PB8144S.
       END PROGRAM PB8144D.
