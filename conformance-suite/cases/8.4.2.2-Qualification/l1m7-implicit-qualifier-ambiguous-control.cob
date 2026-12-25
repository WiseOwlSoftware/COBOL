      *>--- conformance-case
      *> id: l1m7-implicit-qualifier-ambiguous-control
      *> rules: [SR-8.4.2.2.1-5, 2014-SR-8.4.1.1-5,
      *>    2002-SR-8.4.1.1-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1m7-implicit-qualifier-ambiguous: the explicit
      *> qualifier B establishes uniqueness within G (§2023:8.4.2.2.1
      *> SR5). CNT OF B is 2, so G has 1 + 1 + 2 characters; with CNT
      *> OF A it would have 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7IQC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A.
             10 CNT PIC 9.
          05 B.
             10 CNT PIC 9.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON
             CNT OF B.
       01 L PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO CNT OF A
           MOVE 2 TO CNT OF B
           MOVE FUNCTION LENGTH (G) TO L
           IF L = 4
               DISPLAY "CNT OF B"
           ELSE
               DISPLAY "ANOTHER CNT"
           END-IF
           STOP RUN.
