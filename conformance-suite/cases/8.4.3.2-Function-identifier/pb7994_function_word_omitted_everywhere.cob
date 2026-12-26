      *>--- conformance-case
      *> id: pb7994_function_word_omitted_everywhere
      *> rules: [SR-8.4.3.2.3-2, GR-8.4.3.2.4-1, FMT-8.4.3.2.2,
      *>    GR-8.4.3.2.4-3, 2014-SR-8.4.2.2.2-5,
      *>    SR-8.4.3.2.3-5, 2002-SR-8.4.2.2.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:8.4.3.2.3 SR2 (§2002:8.4.2.2.2, §2014:8.4.2.2.2):
      *> the word FUNCTION may be omitted when the name of the function
      *> is one the REPOSITORY paragraph specifies. The reference is
      *> the same function-identifier, a sending operand.
      *> DERIVATION. P7994B returns B"1100", so B"1010" B-AND P7994B is
      *> B"1000" and B-NOT P7994B is B"0011"; P7994O returns an object
      *> whose property P is "prop"; P7994T returns "text", P7994N 7;
      *> P7994P returns the name of the program P7994SUB, which shows
      *> SUB each time it is called. The methods MT, MN and MB show
      *> the argument they are given: text; 7; 8 for the expression
      *> P7994N + 1; 1100. The inline invocation of MR gives its
      *> argument back: text.
      *> WHY IT CAN FAIL. A position that reads the word as a data-name
      *> refuses it as undefined (kb/Work PB7994).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7994T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(4).
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE "text" TO RES
           GOBACK.
       END FUNCTION P7994T.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7994N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE 7 TO RES
           GOBACK.
       END FUNCTION P7994N.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7994B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 1(4).
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE B"1100" TO RES
           GOBACK.
       END FUNCTION P7994B.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7994P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(8).
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE "P7994SUB" TO RES
           GOBACK.
       END FUNCTION P7994P.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7994O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7994C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES USAGE OBJECT REFERENCE P7994C.
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           INVOKE P7994C "NEW" RETURNING RES
           GOBACK.
       END FUNCTION P7994O.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7994KOF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7994C
           PROPERTY P
           FUNCTION P7994T
           FUNCTION P7994N
           FUNCTION P7994B
           FUNCTION P7994P
           FUNCTION P7994O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE P7994C.
       01 BX PIC 1(4) VALUE B"1010".
       01 BR PIC 1(4).
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P7994C "NEW" RETURNING A
           COMPUTE BR = P7994B
           IF BR = B"1100" DISPLAY "BOOLEAN 1 OK" END-IF
           COMPUTE BR = BX B-AND P7994B
           IF BR = B"1000" DISPLAY "BOOLEAN 2 OK" END-IF
           COMPUTE BR = B-NOT P7994B
           IF BR = B"0011" DISPLAY "BOOLEAN 3 OK" END-IF
           IF (P7994B) = B"1100" DISPLAY "BOOLEAN 4 OK" END-IF
           CALL P7994P
           CANCEL P7994P
           CALL P7994P
           INVOKE A "MT" USING P7994T
           INVOKE A "MT" USING BY CONTENT P7994T
           INVOKE A "MN" USING P7994N
           INVOKE A "MN" USING BY CONTENT P7994N
           INVOKE A "MN" USING P7994N + 1
           INVOKE A "MB" USING P7994B
           INVOKE A "MB" USING BY CONTENT P7994B
           MOVE A :: "MR" (P7994T) TO X
           DISPLAY "INLINE " X
           MOVE P OF P7994O TO X
           DISPLAY "PROPERTY " X
           STOP RUN.
       END PROGRAM P7994KOF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7994SUB.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "SUB"
           GOBACK.
       END PROGRAM P7994SUB.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7994C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC X(4) VALUE "prop" PROPERTY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X(4).
       PROCEDURE DIVISION USING P1.
       M-P.
           DISPLAY "MT " P1.
       END METHOD MT.
       IDENTIFICATION DIVISION.
       METHOD-ID. MN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9.
       01 P1X REDEFINES P1 PIC X.
       PROCEDURE DIVISION USING P1.
       M-P.
           DISPLAY "MN " P1X.
       END METHOD MN.
       IDENTIFICATION DIVISION.
       METHOD-ID. MB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 1(4).
       PROCEDURE DIVISION USING P1.
       M-P.
           IF P1 = B"1100" DISPLAY "MB OK"
             ELSE DISPLAY "MB WRONG" END-IF.
       END METHOD MB.
       IDENTIFICATION DIVISION.
       METHOD-ID. MR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X(4).
       01 R PIC X(4).
       PROCEDURE DIVISION USING P1 RETURNING R.
       M-P.
           MOVE P1 TO R.
       END METHOD MR.
       END OBJECT.
       END CLASS P7994C.
