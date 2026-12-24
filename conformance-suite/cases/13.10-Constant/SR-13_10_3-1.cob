      *>--- conformance-case
      *> id: SR-13_10_3-1
      *> rules: [SR-13.10.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.10.3 SR1: the operand 12.50 is one numeric literal, so
      *> it is a literal and no arithmetic-expression, and C-PRICE is
      *> written as 12.50 (§2023:13.10.4 GR1). C-N is an OCCURS integer.
      *> Fails if the operand is taken as an arithmetic-expression: the
      *> constant is then an integer literal (§2023:13.10.4 GR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-N     CONSTANT AS 3.
       01  C-PRICE CONSTANT AS 12.50.
       01  W-TAB.
           05  W-EL PIC 9 OCCURS C-N TIMES.
       01  W-PRICE PIC 99V99 VALUE C-PRICE.
       01  E-PRICE PIC 99.99.
       01  E-N     PIC 9.
       01  E-N-E PIC X.
       PROCEDURE DIVISION.
           MOVE W-PRICE TO E-PRICE
           DISPLAY E-PRICE
           MOVE C-N TO E-N
           MOVE E-N TO E-N-E
           DISPLAY E-N-E
           STOP RUN.
