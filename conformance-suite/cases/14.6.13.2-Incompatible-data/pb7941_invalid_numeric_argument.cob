      *>--- conformance-case
      *> id: pb7941_invalid_numeric_argument
      *> rules: [GR-14.6.13.2-1, GR-14.6.13.2-2,
      *>    2014-GR-14.6.12.2-1, 2014-GR-14.6.12.2-2,
      *>    2002-GR-14.5.12.2-1, GR-14.2.3-9, GR-14.2.3-10,
      *>    2014-GR-14.2.3-9, 2014-GR-14.2.3-10, 2002-GR-14.1.3-9,
      *>    2002-GR-14.1.3-10]
      *> accept: {from: 2002}
      *> requires: [A.3-22, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7941. An argument passed BY CONTENT or BY VALUE to
      *> a contained program (AS NESTED), a function or a method is
      *> the sending operand of a COMPUTE statement when the formal
      *> parameter is numeric, and BY CONTENT of a MOVE statement when
      *> it is alphanumeric, edited or boolean (GR9 and GR10: 2023 and
      *> 2014 14.2.3, 2002 14.1.3). A numeric sending operand whose
      *> content "would evaluate to false in a numeric class
      *> condition" sets EC-DATA-INCOMPATIBLE (2023 14.6.13.2 GR2,
      *> 2014 14.6.12.2 GR2; 2002 14.5.12.2 GR1), and a boolean one
      *> does so for the boolean class condition (GR1), before the
      *> activation. So each argument of the first part prints
      *> RAISED and never IN; a compiler that decodes the argument
      *> without the test prints IN.
      *> The items are a zoned item, a packed one, one with a separate
      *> sign, a table element and a renamed item. BY REFERENCE sends
      *> nothing (GR8), so that program is activated. Valid content
      *> raises nothing and arrives with its value, passed on by
      *> PB7941FW too. With checking off the content is undefined and
      *> the activation goes on.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7941C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
       P.
           DISPLAY "   IN".
       END METHOD MC.
       METHOD-ID. MV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(5).
       PROCEDURE DIVISION USING BY VALUE L.
       P.
           DISPLAY "   IN".
       END METHOD MV.
       END OBJECT.
       END CLASS PB7941C.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7941F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC S9(5).
       01 LX REDEFINES L PIC X(5).
       01 R PIC X.
       PROCEDURE DIVISION USING BY VALUE L RETURNING R.
       P.
           MOVE "F" TO R GOBACK.
       END FUNCTION PB7941F.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7941A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7941C FUNCTION PB7941F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB7941C.
       01 G.
          05 N PIC 9(3).
          05 P PIC 9(3) COMP-3.
          05 S PIC S9(3) SIGN LEADING SEPARATE.
          05 T PIC 9(2) OCCURS 2.
          05 B PIC 1(4).
       66 RN RENAMES N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       H-P.
           DISPLAY "   RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE ALL "A" TO G
           DISPLAY "N VALUE"
           CALL "PB7941V5" AS NESTED USING BY VALUE N
           DISPLAY "P VALUE"
           CALL "PB7941V5" AS NESTED USING BY VALUE P
           DISPLAY "S VALUE"
           CALL "PB7941V5" AS NESTED USING BY VALUE S
           DISPLAY "T(2) VALUE"
           CALL "PB7941V5" AS NESTED USING BY VALUE T(2)
           DISPLAY "RN VALUE"
           CALL "PB7941V5" AS NESTED USING BY VALUE RN
           DISPLAY "N FLOAT CONTENT"
           CALL "PB7941CFL" AS NESTED USING BY CONTENT N
           DISPLAY "N TEXT CONTENT"
           CALL "PB7941CX" AS NESTED USING BY CONTENT N
           DISPLAY "N EDITED CONTENT"
           CALL "PB7941CE" AS NESTED USING BY CONTENT N
           DISPLAY "B BOOLEAN CONTENT"
           CALL "PB7941CB" AS NESTED USING BY CONTENT B
           DISPLAY "N FUNCTION"
           DISPLAY FUNCTION PB7941F(N)
           DISPLAY "N BY REFERENCE: NO SENDER"
           CALL "PB7941R3" AS NESTED USING BY REFERENCE N
           INVOKE PB7941C "NEW" RETURNING O
           DISPLAY "N INVOKE CONTENT"
           INVOKE O "MC" USING BY CONTENT N
           DISPLAY "N INVOKE VALUE"
           INVOKE O "MV" USING BY VALUE N
           DISPLAY "VALID"
           MOVE 12 TO N MOVE 34 TO P MOVE -56 TO S
           CALL "PB7941V5" AS NESTED USING BY VALUE N
           CALL "PB7941V5" AS NESTED USING BY VALUE P
           CALL "PB7941V5" AS NESTED USING BY VALUE S
           CALL "PB7941FW" AS NESTED USING N
           DISPLAY FUNCTION PB7941F(N)
       >>TURN EC-DATA-INCOMPATIBLE CHECKING OFF
           MOVE ALL "A" TO G
           DISPLAY "NOT CHECKED"
           CALL "PB7941CX" AS NESTED USING BY CONTENT N
           CALL "PB7941CFL" AS NESTED USING BY CONTENT N
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7941V5.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC S9(5).
       PROCEDURE DIVISION USING BY VALUE L.
       S-P.
           DISPLAY "   IN " L GOBACK.
       END PROGRAM PB7941V5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7941CFL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L FLOAT-LONG.
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "   IN" GOBACK.
       END PROGRAM PB7941CFL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7941CX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "   IN" GOBACK.
       END PROGRAM PB7941CX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7941CE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC ZZ9.
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "   IN" GOBACK.
       END PROGRAM PB7941CE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7941CB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "   IN" GOBACK.
       END PROGRAM PB7941CB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7941R3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "   IN" GOBACK.
       END PROGRAM PB7941R3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7941FW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
       S-P.
           CALL "PB7941V5B" AS NESTED USING BY VALUE L GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7941V5B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC S9(5).
       PROCEDURE DIVISION USING BY VALUE L.
       S-P.
           DISPLAY "   IN " L GOBACK.
       END PROGRAM PB7941V5B.
       END PROGRAM PB7941FW.
       END PROGRAM PB7941A.
