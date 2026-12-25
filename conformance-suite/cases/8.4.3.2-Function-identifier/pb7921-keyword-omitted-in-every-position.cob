      *>--- conformance-case
      *> id: pb7921-keyword-omitted-in-every-position
      *> rules: [SR-8.4.3.2.3-2, SR-14.9.4.3-1, SR-14.9.23.3-8,
      *>    SR-8.4.3.9.3-2, 2014-SR-8.4.2.2.2-2, 2002-SR-8.4.2.2.2-2,
      *>    2002-SR-14.8.4.2-1, 2014-SR-14.9.4.2-1,
      *>    2002-SR-14.8.22.2-8, 2014-SR-14.9.22.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:8.4.3.2.3 SR2 (§2014:8.4.2.2.2 SR2,
      *> §2002:8.4.2.2.2 SR2) lets the word FUNCTION be omitted
      *> before a function-prototype-name and an intrinsic function
      *> of the REPOSITORY paragraph. The rule names no position, so
      *> a function-identifier written without the word stands
      *> wherever one written with it does. Each statement below
      *> writes one so:
      *> the target of CALL and of CANCEL and the operand of ADDRESS
      *> OF PROGRAM (PB7921SB runs twice), INVOKE's method name (SHOW
      *> runs), an INVOKE argument and an inline invocation's
      *> argument (ECHO returns "AB" each time), the object of an
      *> object property (PX is "PV"), and a boolean operand of
      *> COMPUTE, of B-NOT, of IF and of EVALUATE TRUE (B"1", B"0",
      *> and two true conditions).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7921KA.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PX PIC X(2) VALUE "PV" PROPERTY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ECHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC X(2).
       01  R PIC X(2).
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE A TO R.
       END METHOD ECHO.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "SHOWN".
       END METHOD SHOW.
       END FACTORY.
       END CLASS PB7921KA.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7921FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(8).
       PROCEDURE DIVISION RETURNING R.
           MOVE "PB7921SB" TO R
           GOBACK.
       END FUNCTION PB7921FN.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7921FX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE "AB" TO R
           GOBACK.
       END FUNCTION PB7921FX.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7921FM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "SHOW" TO R
           GOBACK.
       END FUNCTION PB7921FM.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7921FB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC 1.
       PROCEDURE DIVISION RETURNING R.
           MOVE B"1" TO R
           GOBACK.
       END FUNCTION PB7921FB.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7921FO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7921KA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE
               FACTORY OF PB7921KA.
       PROCEDURE DIVISION RETURNING R.
           SET R TO PB7921KA
           GOBACK.
       END FUNCTION PB7921FO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7921KO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7921KA
           PROPERTY PX
           FUNCTION PB7921FN
           FUNCTION PB7921FX
           FUNCTION PB7921FM
           FUNCTION PB7921FB
           FUNCTION PB7921FO
           FUNCTION BOOLEAN-OF-INTEGER INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Q USAGE PROGRAM-POINTER.
       01  U USAGE OBJECT REFERENCE.
       01  K USAGE OBJECT REFERENCE FACTORY OF PB7921KA.
       01  R PIC X(2).
       01  B PIC 1.
       01  BX PIC X.
       PROCEDURE DIVISION.
           CALL PB7921FN()
           CANCEL PB7921FN()
           SET Q TO ADDRESS OF PROGRAM PB7921FN()
           CALL Q
           SET U TO PB7921KA
           SET K TO PB7921KA
           INVOKE U PB7921FM()
           INVOKE K "ECHO" USING BY CONTENT PB7921FX() RETURNING R
           DISPLAY "ARG " R
           MOVE SPACES TO R
           MOVE K :: "ECHO" (PB7921FX()) TO R
           DISPLAY "INLINE " R
           MOVE PX OF PB7921FO() TO R
           DISPLAY "PROPERTY " R
           COMPUTE B = PB7921FB()
           MOVE B TO BX
           DISPLAY "B=" BX
           COMPUTE B = B-NOT BOOLEAN-OF-INTEGER(1 1)
           MOVE B TO BX
           DISPLAY "NOT=" BX
           IF PB7921FB() DISPLAY "IF" END-IF
           EVALUATE TRUE
               WHEN BOOLEAN-OF-INTEGER(1 1) DISPLAY "WHEN"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
       END PROGRAM PB7921KO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7921SB.
       PROCEDURE DIVISION.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM PB7921SB.
