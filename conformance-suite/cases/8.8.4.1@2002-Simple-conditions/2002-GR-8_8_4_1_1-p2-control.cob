      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1-p2-control
      *> rules: [2002-GR-8.8.4.1.1-p2, 2014-GR-8.8.4.1.1-p2,
      *>    2002-FMT-8.8.4.1.1.1, 2014-FMT-8.8.4.1.1.1,
      *>    FMT-8.8.4.2.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-8_8_4_1_1-p2: the same program with
      *> the operator =, which format 3 has. P2 is set to the address
      *> in P1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRORD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X.
       01  P1 USAGE POINTER.
       01  P2 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO ADDRESS OF X
           SET P2 TO P1
           IF P1 = P2
               DISPLAY "RELATION TRUE"
           ELSE
               DISPLAY "RELATION FALSE"
           END-IF
           STOP RUN.
