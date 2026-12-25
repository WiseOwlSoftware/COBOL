      *>--- conformance-case
      *> id: set-function-pointer-of-another-signature
      *> rules: [SR-14.9.39.3-20, 2014-SR-14.9.35.2-20]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: set_function_pointer_of_the_same_signature
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR20 (§2014:14.9.35.2 SR20): "The
      *> function-prototypes associated with identifier-12 and
      *> identifier-13 shall have the same signature." The function of Q
      *> has a parameter, that of P1 has none.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SFPSIG1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION SFPSIG1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SFPSIG2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
       F-P.
           MOVE A TO R
           GOBACK.
       END FUNCTION SFPSIG2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFPSIGN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SFPSIG1
           FUNCTION SFPSIG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE FUNCTION-POINTER TO SFPSIG1.
       01 P2 USAGE FUNCTION-POINTER TO SFPSIG1.
       01 Q USAGE FUNCTION-POINTER TO SFPSIG2.
       PROCEDURE DIVISION.
       M-P.
           SET P2 TO ADDRESS OF FUNCTION SFPSIG1
           SET Q TO ADDRESS OF FUNCTION SFPSIG2
<<         SET P1 TO Q
           IF P1 = P2 AND Q NOT = NULL
               DISPLAY "SAME SIGNATURE"
           END-IF
           STOP RUN.
       END PROGRAM SFPSIGN.
