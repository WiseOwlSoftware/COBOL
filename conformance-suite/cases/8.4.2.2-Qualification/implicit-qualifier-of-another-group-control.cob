      *>--- conformance-case
      *> id: implicit-qualifier-of-another-group-control
      *> rules: [SR-8.4.2.2.1-5, 2014-SR-8.4.1.1-5, 2002-SR-8.4.1.1-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 SR5 (§2014:8.4.1.1 SR5, §2002:8.4.1.1 SR5)
      *> admits an unqualified data-name in a clause "whose subject is
      *> subordinate to the same group item as that data-name". Here the
      *> name has the qualifier it needs. The control of
      *> implicit-qualifier-of-another-group: CNT OF G2 is 2, so G3 has
      *> 2 characters; with CNT OF G1 it would have 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103QUC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 CNT PIC 9 VALUE 1.
       01 G2.
          05 CNT PIC 9 VALUE 2.
       01 G3.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON CNT OF G2.
       01 L PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (G3) TO L
           IF L = 2 DISPLAY "CNT OF G2" ELSE DISPLAY "WRONG" END-IF
           STOP RUN.
