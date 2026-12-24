      *>--- conformance-case
      *> id: suite14-initialize-replacing-program-literal
      *> rules: [2002-SR-14.8.19.2-2, 2014-SR-14.9.19.2-2,
      *>    SR-14.9.20.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_initialize_replacing_pointer_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.19.2 SR2: "For each DATA-POINTER, FUNCTION-POINTER,
      *> OBJECT-REFERENCE, or PROGRAM-POINTER phrase specified as the
      *> category-name in the REPLACING phrase, identifier-2 shall be
      *> specified."
      *> The marked PROGRAM-POINTER phrase has a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WDAC49CB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC X.
       01  P1 USAGE POINTER.
       01  P2 USAGE POINTER.
       01  O1 USAGE OBJECT REFERENCE.
       01  O2 USAGE OBJECT REFERENCE BASE.
       01  R1 USAGE PROGRAM-POINTER.
       01  R2 USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P2 TO ADDRESS OF X
           INVOKE BASE "NEW" RETURNING O2
           SET R2 TO ADDRESS OF PROGRAM "WDAC49CB"
           INITIALIZE P1 REPLACING DATA-POINTER DATA BY P2
           INITIALIZE O1 REPLACING OBJECT-REFERENCE DATA BY O2
<<         INITIALIZE R1 REPLACING PROGRAM-POINTER DATA BY "A"
           IF P1 = P2 AND P1 NOT = NULL
               DISPLAY "DATA-POINTER"
           END-IF
           IF O1 = O2 AND O1 NOT = NULL
               DISPLAY "OBJECT-REFERENCE"
           END-IF
           IF R1 = R2 AND R1 NOT = NULL
               DISPLAY "PROGRAM-POINTER"
           END-IF
           STOP RUN.
       END PROGRAM WDAC49CB.
