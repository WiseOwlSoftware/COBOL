      *>--- conformance-case
      *> id: g2-rem-alphanumeric-argument
      *> rules: [2002-AR-15.64.2-1, 2014-RV-15.6-T22.66,
      *>    2014-AR-15.72.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.64.2 AR1 - "Argument-1 and argument-2 shall be of
      *>   class numeric."
      *> A is PIC X(3): class alphanumeric (§2002:8.5.2 Table 3), not
      *> numeric, so the reference must be refused at compile time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REM01N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC X(3) VALUE "100".
       01  R       PIC S9(6)V99.
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R = FUNCTION REM(A 4)
           STOP RUN.
