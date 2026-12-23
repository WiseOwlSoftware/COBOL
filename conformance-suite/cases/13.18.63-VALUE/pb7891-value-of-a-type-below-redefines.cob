      *>--- conformance-case
      *> id: pb7891-value-of-a-type-below-redefines
      *> rules: [SR-13.18.63.3-12, 2002-SR-13.16.61.2-10,
      *>    2014-SR-13.18.63.2-11, GR-13.18.57.4-1,
      *>    2002-GR-13.16.55.3-1, 2014-GR-13.18.57.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> §2023:13.18.63.3 SR12: "The VALUE clause shall not be
      *> specified in a data description entry that contains a
      *> REDEFINES clause or in an entry that is subordinate to an
      *> entry containing a REDEFINES clause." The type brings Y and
      *> its VALUE clause below B (§2023:13.18.57.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 Y PIC X VALUE "A".
       01 R.
          05 A PIC X VALUE "Q".
          05 B REDEFINES A.
             10 C TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY Y
           STOP RUN.
