      *>--- conformance-case
      *> id: set-function-pointer-later-receiver-of-another-signature
      *> rules: [SR-14.9.39.3-20, 2014-SR-14.9.35.2-20]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: set-function-pointer-later-receiver-of-another-signature-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR20 (§2014:14.9.35.2 SR20): "The
      *> function-prototypes associated with identifier-12 and
      *> identifier-13 shall have the same signature", and format 8
      *> repeats identifier-12. The function of Q and P2 has a parameter,
      *> that of the second receiver P1 has none. Fails if only the
      *> first receiver is checked.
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
       01 P1 USAGE FUNCTION-POINTER TO SFLSIG1.
       01 P2 USAGE FUNCTION-POINTER TO SFLSIG2.
       01 Q USAGE FUNCTION-POINTER TO SFLSIG2.
       PROCEDURE DIVISION.
       M-P.
           SET Q TO ADDRESS OF FUNCTION SFLSIG2
<<         SET P2 P1 TO Q
           IF P2 = Q AND P1 NOT = NULL
               DISPLAY "BOTH SET"
           END-IF
           STOP RUN.
       END PROGRAM SFLMAIN.
