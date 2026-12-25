      *>--- conformance-case
      *> id: omitted_in_function_method_and_program
      *> rules: [2002-GR-8.8.4.1.7.3-1, 2002-GR-8.8.4.1.7.3-2,
      *>    2002-SR-8.4.2.2.2-7, 2002-GR-8.4.2.2.3-6,
      *>    2002-SR-8.4.2.2.2-4, 2002-SR-8.8.4.1.7.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.7.3 GR1: the condition is true a) for the
      *> word OMITTED, b) for a trailing argument left out, c) for
      *> an argument that is itself a formal parameter whose
      *> condition is true. GR2: IS NOT OMITTED is one condition,
      *> the opposite of it. All formal parameters are OPTIONAL, as
      *> §2002:8.4.2.2.2 SR7 requires for OMITTED.
      *> Function OMTFUN shows its two parameters, G given, O
      *> omitted: (OMITTED W) OG, (W OMITTED) GO, (W) GO by GR6 of
      *> §2002:8.4.2.2.3, (W W) GG.
      *> Factory method TAKE: OMITTED, then GIVEN ABCD. Method PASS
      *> hands its parameter on to TAKE: OMITTED by c), then GIVEN
      *> ABCD. The nested program OMTSUB: OMITTED, GIVEN ABCD; and
      *> without any argument OMITTED by b).
      *> Fails if one of the three cases is taken for a given
      *> argument, or NOT is not the opposite.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OMTFUN.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC X(4).
       01  B PIC X(4).
       01  R PIC X(2).
       PROCEDURE DIVISION USING OPTIONAL A OPTIONAL B RETURNING R.
       FUN-PARA.
           MOVE "GO" TO R
           IF A IS OMITTED
               MOVE "O" TO R(1:1)
           END-IF
           IF B IS NOT OMITTED
               MOVE "G" TO R(2:1)
           END-IF
           GOBACK.
       END FUNCTION OMTFUN.
       IDENTIFICATION DIVISION.
       CLASS-ID. OMTCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL P.
       TAKE-PARA.
           IF P IS OMITTED
               DISPLAY "METHOD OMITTED"
           ELSE
               DISPLAY "METHOD GIVEN " P
           END-IF
           EXIT METHOD.
       END METHOD TAKE.
       METHOD-ID. PASS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL P.
       PASS-PARA.
           INVOKE SELF "TAKE" USING P
           EXIT METHOD.
       END METHOD PASS.
       END FACTORY.
       END CLASS OMTCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMTARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OMTCLS
           FUNCTION OMTFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "ABCD".
       01  W2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION OMTFUN (OMITTED W) TO W2
           DISPLAY "F " W2
           MOVE FUNCTION OMTFUN (W OMITTED) TO W2
           DISPLAY "F " W2
           MOVE FUNCTION OMTFUN (W) TO W2
           DISPLAY "F " W2
           MOVE FUNCTION OMTFUN (W W) TO W2
           DISPLAY "F " W2
           INVOKE OMTCLS "TAKE" USING OMITTED
           INVOKE OMTCLS "TAKE" USING W
           INVOKE OMTCLS "PASS" USING OMITTED
           INVOKE OMTCLS "PASS" USING W
           CALL "OMTSUB" AS NESTED USING OMITTED
           CALL "OMTSUB" AS NESTED USING W
           CALL "OMTSUB" AS NESTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMTSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL P.
       SUB-PARA.
           IF P IS NOT OMITTED
               DISPLAY "PROGRAM GIVEN " P
           ELSE
               DISPLAY "PROGRAM OMITTED"
           END-IF
           EXIT PROGRAM.
       END PROGRAM OMTSUB.
       END PROGRAM OMTARG.
