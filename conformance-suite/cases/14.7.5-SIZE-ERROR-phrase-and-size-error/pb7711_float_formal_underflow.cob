      *>--- conformance-case
      *> id: pb7711_float_formal_underflow
      *> rules: [GR-14.2.3-9, GR-14.7.5-L3.5]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-22, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> An argument BY CONTENT into a FLOAT-BINARY-32 formal parameter
      *> of another description: the formal's record is filled by "a
      *> COMPUTE statement without the ROUNDED phrase" (§2023:14.2.3
      *> GR9), and that COMPUTE has no SIZE ERROR phrase. 1.0E-60 is an
      *> underflow in the formal: §2014:14.7.4 no-phrase rule 5 sets
      *> EC-SIZE-TRUNCATION in the activating element, before the
      *> activation, so the CALL does not happen; at 2023 rule 5 needs
      *> PROHIBITED rounding, and the formal holds zero.
      *> The control passes 0.5, which the formal holds.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7711FF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L USAGE FLOAT-BINARY-64.
       01  RAISED PIC X(20).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-P.
           MOVE FUNCTION EXCEPTION-STATUS TO RAISED
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 0.5 TO L
           CALL "PB7711FC" AS NESTED USING BY CONTENT L.
           MOVE "NONE" TO RAISED
           MOVE 1.0E-60 TO L
           CALL "PB7711FC" AS NESTED USING BY CONTENT L.
           DISPLAY "RAISED " RAISED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7711FC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION USING P.
       SUB-P.
           IF P = 0 DISPLAY "FORMAL IS ZERO"
           ELSE DISPLAY "FORMAL IS NOT ZERO" END-IF
           GOBACK.
       END PROGRAM PB7711FC.
       END PROGRAM PB7711FF.
