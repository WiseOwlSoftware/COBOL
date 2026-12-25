      *>--- conformance-case
      *> id: 2014-SR-11_5_2-1
      *> rules: [2014-SR-11.5.2-1, SR-11.5.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.5.3 SR1 (§2014:11.5.2 SR1): "Literal-1 shall be an
      *> alphanumeric literal or a national literal and shall be neither
      *> a figurative constant nor a zero-length literal." Literal-1 is
      *> national here, and the function is referenced by the same
      *> national literal in the REPOSITORY paragraph. Fails if the
      *> literal is refused or if the name does not reach the function.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G1152F AS N"G1152NAT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R
           GOBACK.
       END FUNCTION G1152F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION K AS N"G1152NAT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION K TO V
           DISPLAY V
           STOP RUN.
       END PROGRAM MAINP.
