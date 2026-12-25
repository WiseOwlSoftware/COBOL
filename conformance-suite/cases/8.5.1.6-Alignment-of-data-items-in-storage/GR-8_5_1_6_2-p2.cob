      *>--- conformance-case
      *> id: GR-8_5_1_6_2-p2
      *> rules: [GR-8.5.1.6.2-p2, 2014-GR-8.5.1.5.2-p2,
      *>    GR-8.5.1.6.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.2. National items after bit items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGNN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PTR-G   USAGE POINTER.
       01  PTR-N   USAGE POINTER.
       01  OUTER.
           05  LEAD-X      PIC X.
           05  GRP.
               10  NAT-ITEM    PIC N(3) USAGE NATIONAL.
               10  ALP-ITEM    PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PTR-G TO ADDRESS OF GRP
           SET PTR-N TO ADDRESS OF NAT-ITEM
           IF PTR-G = PTR-N
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
