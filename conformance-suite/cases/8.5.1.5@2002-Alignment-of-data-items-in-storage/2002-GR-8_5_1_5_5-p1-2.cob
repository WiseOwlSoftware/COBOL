      *>--- conformance-case
      *> id: 2002-GR-8_5_1_5_5-p1-2
      *> rules: [2002-GR-8.5.1.5.5-p1, 2014-GR-13.18.29.3-1,
      *>    2014-GR-8.5.1.5.5-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.5.5 p1: a strongly-typed group is aligned on a byte
      *> boundary. TG, a strongly-typed group of bit items, follows the
      *> 3-bit item B1 at the same level: it starts in the next byte, so
      *> the record is 2 bytes. The control record has a bit group in
      *> the same place, which packs at the next bit and is 1 byte.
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
       01  N PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION BYTE-LENGTH(G) TO N
           DISPLAY "TYPED=" N
           MOVE FUNCTION BYTE-LENGTH(H) TO N
           DISPLAY "BIT GROUP=" N
           STOP RUN.
