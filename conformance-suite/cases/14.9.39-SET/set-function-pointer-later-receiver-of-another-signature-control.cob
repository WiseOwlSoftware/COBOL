      *>--- conformance-case
      *> id: set-function-pointer-later-receiver-of-another-signature-control
      *> rules: [SR-14.9.39.3-20, 2014-SR-14.9.35.2-20]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of
      *> set-function-pointer-later-receiver-of-another-signature: the
      *> second receiver is associated with the function of Q too, and
      *> both receivers take the address in Q.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SFLSIG1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION SFLSIG1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SFLSIG2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING A RETURNING R.
       F-P.
           MOVE A TO R
           GOBACK.
       END FUNCTION SFLSIG2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFLMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SFLSIG1
           FUNCTION SFLSIG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE FUNCTION-POINTER TO SFLSIG2.
       01 P2 USAGE FUNCTION-POINTER TO SFLSIG2.
       01 Q USAGE FUNCTION-POINTER TO SFLSIG2.
       PROCEDURE DIVISION.
       M-P.
           SET Q TO ADDRESS OF FUNCTION SFLSIG2
           SET P2 P1 TO Q
           IF P2 = Q AND P1 NOT = NULL
               DISPLAY "BOTH SET"
           END-IF
           STOP RUN.
       END PROGRAM SFLMAIN.
