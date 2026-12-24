      *>--- conformance-case
      *> id: pb7880_usage_byte_order_same_as_group
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2]
      *> accept: {from: 2014}
      *> requires: [A.3-12, A.3-17, A.3-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7880 - ISO 2023:13.18.60.3 SR2 (2014:13.18.60.2 SR2,
      *> 2002:13.16.58.2 SR2): a USAGE clause of a group may be written
      *> again for a subordinate, "but the same usage shall be specified
      *> in both entries".
      *> The endianness-phrase is part of the clause, and where none is
      *> written the OPTIONS paragraph implies it (2023:13.18.60.4 GR19 c),
      *> 2014:13.18.60.3 GR18 c)): here HIGH-ORDER-RIGHT. So A, which
      *> writes the phrase, agrees with G, which writes none; B, which
      *> writes none, with H; and C with K, both HIGH-ORDER-LEFT. The
      *> stored bytes show the order: 1.0 in binary32 is 3F800000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7880BO.
       OPTIONS.
           FLOAT-BINARY DEFAULT IS HIGH-ORDER-RIGHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE FLOAT-BINARY-32.
           05  A USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
       01  H USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT.
           05  B USAGE FLOAT-BINARY-32.
       01  K USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
           05  C USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO A B C
           IF G = X"0000803F" DISPLAY "A LITTLE-ENDIAN" END-IF
           IF H = X"0000803F" DISPLAY "B LITTLE-ENDIAN" END-IF
           IF K = X"3F800000" DISPLAY "C BIG-ENDIAN" END-IF
           STOP RUN.
