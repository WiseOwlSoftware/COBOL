      *>--- conformance-case
      *> id: set_function_pointer_of_the_same_signature
      *> rules: [SR-14.9.39.3-20, 2014-SR-14.9.35.2-20,
      *>    2014-GR-14.9.35.3-14, GR-14.9.39.4-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The legal program of set-function-pointer-of-another-signature:
      *> P1 and P2 are associated with the same function-prototype.
      *> §2023:14.9.39.3 SR20 (§2014:14.9.35.2 SR20): "The
      *> function-prototypes associated with identifier-12 and
      *> identifier-13 shall have the same signature." P3 is associated
      *> with SFPSIG3, another function of that signature, and P1 takes
      *> its address, which is not that of SFPSIG1.
      *> Fails if the names of the prototypes are compared.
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
       FUNCTION-ID. SFPSIG3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE 3 TO R
           GOBACK.
       END FUNCTION SFPSIG3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFPSIGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SFPSIG1
           FUNCTION SFPSIG2
           FUNCTION SFPSIG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE FUNCTION-POINTER TO SFPSIG1.
       01 P2 USAGE FUNCTION-POINTER TO SFPSIG1.
       01 P3 USAGE FUNCTION-POINTER TO SFPSIG3.
       01 Q USAGE FUNCTION-POINTER TO SFPSIG2.
       PROCEDURE DIVISION.
       M-P.
           SET P2 TO ADDRESS OF FUNCTION SFPSIG1
           SET Q TO ADDRESS OF FUNCTION SFPSIG2
           SET P1 TO P2
           IF P1 = P2 AND Q NOT = NULL
               DISPLAY "SAME SIGNATURE"
           END-IF
           SET P3 TO ADDRESS OF FUNCTION SFPSIG3
           SET P1 TO P3
           IF P1 = P3 AND P1 NOT = P2
               DISPLAY "SAME SIGNATURE, ANOTHER FUNCTION"
           END-IF
           STOP RUN.
       END PROGRAM SFPSIGM.
