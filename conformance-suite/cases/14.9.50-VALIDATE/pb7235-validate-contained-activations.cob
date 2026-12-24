      *>--- conformance-case
      *> id: pb7235-validate-contained-activations
      *> rules: [GR-13.18.17.4-2, GR-13.18.64.4-3, GR-13.18.18.4-3, GR-13.18.62.4-4, GR-13.18.27.4-2, GR-14.9.50.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The container's GLOBAL R writes a DEFAULT clause and a VARYING
      *> clause, and its GLOBAL MSG a VALIDATE-STATUS clause, whose
      *> operands activate the user-defined function PB7235IX (its
      *> result is its argument), and its contained program validates R
      *> (§2023:13.18.27.4 GR2). DT and CODES are the container's local
      *> items, which the clauses name (no global-name rule applies). A
      *> function's value "is determined when the function is referenced
      *> at runtime"
      *> (§2023:8.4.3.2.4 GR1), here in the contained program's VALIDATE
      *> statement.
      *>   D contains all spaces, so its default is established
      *>   (§2023:13.18.17.4 GR1a), "the value of the data item
      *>   referenced by identifier-1" (GR2), DV (3) = "CC", which its
      *>   DESTINATION clause moves (§2023:13.18.18.4 GR3).
      *>   K is 2 for T (1): "the value of arithmetic-expression-1 is
      *>   moved to data-name-1" (§2023:13.18.64.4 GR3a), and 1 is
      *>   added for each later occurrence (GR3b), so TV (1), TV (2)
      *>   and TV (3) move to OUT-T (2), OUT-T (3) and OUT-T (4).
      *>   OUTS = CC0123.
      *>   D is not invalid, so the NO ERROR phrase moves "the current
      *>   content of the data item referenced by identifier-1",
      *>   CDE (2) = "Y", to M (§2023:13.18.62.4 GR4).
      *> (The activations were refused, COBOL7363: kb/Work PB7235.)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7235IX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  ARG           PIC 9.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING ARG RETURNING RES.
           MOVE ARG TO RES
           GOBACK.
       END FUNCTION PB7235IX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235VO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7235IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DT.
          05 DV PIC XX OCCURS 3.
       01 R GLOBAL.
          05 D PIC XX DEFAULT DV (FUNCTION PB7235IX (3))
                      DESTINATION OUT-D.
          05 T OCCURS 3 VARYING K FROM FUNCTION PB7235IX (2).
             10 TV PIC 9 DESTINATION OUT-T (K).
       01 CODES.
          05 CDE PIC X OCCURS 3.
       01 MSG GLOBAL.
          05 M PIC X VALIDATE-STATUS CDE (FUNCTION PB7235IX (2))
                     WHEN NO ERROR FOR D.
       01 OUTS GLOBAL.
          05 OUT-D PIC XX.
          05 OUT-T PIC 9 OCCURS 4.
       PROCEDURE DIVISION.
           MOVE "AABBCC" TO DT
           MOVE "  123" TO R
           MOVE "XX0000" TO OUTS
           MOVE "XYZ" TO CODES
           MOVE "*" TO MSG
           CALL "PB7235VI"
           DISPLAY OUTS " " MSG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235VI.
       PROCEDURE DIVISION.
           VALIDATE R
           GOBACK.
       END PROGRAM PB7235VI.
       END PROGRAM PB7235VO.
