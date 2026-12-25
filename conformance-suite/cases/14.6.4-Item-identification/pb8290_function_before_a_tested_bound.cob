      *>--- conformance-case
      *> id: pb8290_function_before_a_tested_bound
      *> rules: [GR-14.6.4-p2, 2014-GR-14.6.4-p2,
      *>    2002-GR-14.5.4-p2, GR-14.6.13.1.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> ISO 14.6.4 7): "the identifiers within a statement are
      *> evaluated in left to right order as the first operation of
      *> the execution of that statement". A function's evaluation,
      *> with the condition in it, comes where the function is
      *> written, and so does the test of a data item's bounds. Every
      *> statement below has two operands that fail, L (50) beyond an
      *> item of 8 positions and I (9) beyond a table of 3 elements;
      *> the condition that exists is that of the operand written
      *> first, whatever the operand is and whether it sends or
      *> receives. Nothing is activated and nothing is stored
      *> (14.9.4.4 GR3a, 8.4.3.2.4 GR6a).
      *>  1,2,5,6,7,16,17  a function before the tested item
      *>  3,4,8,9,11,18    the tested item before the function
      *>  10               two sending operands of INSPECT
      *>  12,14            an argument that is a function before one
      *>                   that crosses BY REFERENCE; 13,15 after it
       >>TURN EC-BOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8290F.
       PROCEDURE DIVISION.
       P1. CALL "PB8290FM" STOP RUN.
       END PROGRAM PB8290F.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(8).
       01 B PIC X(4).
       01 R PIC X.
       PROCEDURE DIVISION USING A B RETURNING R.
       P1. MOVE "r" TO R DISPLAY "  FF ran" GOBACK.
       END FUNCTION FF.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. GG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(8).
       01 B PIC X(4).
       01 R PIC X.
       PROCEDURE DIVISION USING B A RETURNING R.
       P1. MOVE "r" TO R DISPLAY "  GG ran" GOBACK.
       END FUNCTION GG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8290P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(8).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A B.
       P1. DISPLAY "  PB8290P ran" GOBACK.
       END PROGRAM PB8290P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8290Q.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(8).
       01 B PIC X(4).
       PROCEDURE DIVISION USING B A.
       P1. DISPLAY "  PB8290Q ran" GOBACK.
       END PROGRAM PB8290Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8290FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. 
           FUNCTION FF FUNCTION GG
           PROGRAM PB8290P PROGRAM PB8290Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB. 05 T PIC X(4) OCCURS 3.
       01 TN. 05 N PIC 99 OCCURS 3 VALUE 0.
       01 WX PIC X(8) VALUE "abcdefgh".
       01 WR PIC X(8) VALUE "........".
       01 I PIC 99 VALUE 9.
       01 L PIC 99 VALUE 50.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION. USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D1P. DISPLAY "  SUBSCRIPT" RESUME AT NEXT STATEMENT.
       D2 SECTION. USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       D2P. DISPLAY "  REF-MOD" RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "1 STRING"
           STRING FUNCTION UPPER-CASE(WX(1:L)) DELIMITED BY SIZE
               INTO T(I)
           DISPLAY "2 STRING"
           STRING FUNCTION REVERSE(WX(1:L)) DELIMITED BY SIZE
               INTO T(I)
           DISPLAY "3 STRING"
           STRING T(I) FUNCTION UPPER-CASE(WX(1:L)) DELIMITED BY SIZE
               INTO WR
           DISPLAY "4 STRING"
           STRING T(I) FUNCTION UPPER-CASE(WX(1:L)) DELIMITED BY SIZE
               INTO T(I)
           DISPLAY "5 STRING, later sending"
           STRING FUNCTION UPPER-CASE(WX(1:L)) T(I) DELIMITED BY SIZE
               INTO WR
           DISPLAY "6 UNSTRING"
           UNSTRING FUNCTION UPPER-CASE(WX(1:L)) DELIMITED BY "C"
               INTO T(I)
           DISPLAY "7 UNSTRING (delimiter)"
           UNSTRING WX DELIMITED BY FUNCTION UPPER-CASE(WX(1:L))
               INTO T(I)
           DISPLAY "8 UNSTRING"
           UNSTRING T(I) DELIMITED BY FUNCTION UPPER-CASE(WX(1:L))
               INTO WR
           DISPLAY "9 INSPECT"
           INSPECT WX TALLYING N(I) FOR ALL
               FUNCTION UPPER-CASE(WX(1:L))
           DISPLAY "10 INSPECT"
           INSPECT WX REPLACING ALL FUNCTION UPPER-CASE(WX(1:L))
               BY T(I)
           DISPLAY "11 INSPECT"
           INSPECT T(I) REPLACING ALL "a" BY
               FUNCTION REVERSE(WX(1:L))
           DISPLAY "12 CALL"
           CALL PB8290P USING BY CONTENT FUNCTION UPPER-CASE(WX(1:L))
               BY REFERENCE T(I)
           DISPLAY "13 CALL"
           CALL PB8290Q USING BY REFERENCE T(I)
               BY CONTENT FUNCTION UPPER-CASE(WX(1:L))
           DISPLAY "14 FUNCTION"
           MOVE FF(FUNCTION UPPER-CASE(WX(1:L)) T(I))
               TO WR
           DISPLAY "15 FUNCTION"
           MOVE GG(T(I) FUNCTION UPPER-CASE(WX(1:L)))
               TO WR
           DISPLAY "16 STRING (own modification)"
           STRING FUNCTION UPPER-CASE(WX)(1:L) DELIMITED BY SIZE
               INTO T(I)
           DISPLAY "17 STRING, pointer"
           STRING FUNCTION REVERSE(WX(1:L)) DELIMITED BY SIZE
               INTO WR
               WITH POINTER N(I)
           DISPLAY "18 STRING"
           STRING FUNCTION UPPER-CASE(T(I)) DELIMITED BY SIZE INTO WR
               WITH POINTER N(I)
           DISPLAY "[" WR "] [" WX "]"
           STOP RUN.
       END PROGRAM PB8290FM.
