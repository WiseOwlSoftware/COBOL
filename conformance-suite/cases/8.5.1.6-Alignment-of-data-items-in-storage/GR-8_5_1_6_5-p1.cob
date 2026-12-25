      *>--- conformance-case
      *> id: GR-8_5_1_6_5-p1
      *> rules: [GR-8.5.1.6.5-p1, GR-8.5.1.6.3-p4, 2014-GR-8.5.1.5.5-p1,
      *>    2002-GR-8.5.1.5.5-p1, 2002-GR-8.5.1.5.3-p4,
      *>    2014-GR-8.5.1.5.3-p4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.5. Alignment of bit items in a table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TALIGN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  X  PIC 1(3) USAGE BIT.
       01  O TYPEDEF STRONG.
           05  B1 PIC 1(3) USAGE BIT.
           05  TG TYPE T.
       01  G TYPE O.
       01  H.
           05  B2 PIC 1(3) USAGE BIT.
           05  BG GROUP-USAGE BIT.
               10  Y PIC 1(3) USAGE BIT.
       01  N PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION BYTE-LENGTH(G) TO N
           DISPLAY "TYPED=" N
           MOVE FUNCTION BYTE-LENGTH(H) TO N
           DISPLAY "BIT GROUP=" N
           STOP RUN.
