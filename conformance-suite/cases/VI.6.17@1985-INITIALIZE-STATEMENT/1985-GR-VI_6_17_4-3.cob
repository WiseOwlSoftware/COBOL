      *>--- conformance-case
      *> id: 1985-GR-VI_6_17_4-3
      *> rules: [1985-GR-VI.6.17.4-3, 2002-GR-14.8.19.3-5,
      *>    2014-GR-14.9.19.3-5, GR-14.9.20.4-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.4 GR3: "Index data items and elementary FILLER
      *> data items are not affected by the execution of an INITIALIZE
      *> statement."
      *> §2002:14.8.19.3 GR5 a) 2 (§2014:14.9.19.3 GR5, §2023:14.9.20.4
      *> GR5): the receiving operands do not include "elementary data
      *> items with an explicit or implicit FILLER clause" where the
      *> FILLER phrase is not specified, nor, by a) 1, an index data
      *> item, which MOVE does not receive.
      *> Line 1: the elementary FILLER keeps XYZ.
      *> Line 2: the FILLER is a group: its item WS-D becomes a space,
      *> and the elementary FILLER in it keeps E.
      *> Lines 3 and 4: WS-C becomes a space and the index data item
      *> WS-X keeps the index 2.
      *> Fails if a group FILLER is passed over with its items, or if an
      *> index data item or elementary FILLER is given a value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITFILL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-A        PIC X(3) VALUE "ABC".
           05  FILLER      PIC X(3) VALUE "XYZ".
           05  WS-N        PIC 9(3) VALUE 123.
       01  WS-FGRP.
           05  FILLER.
               10  WS-D    PIC X    VALUE "D".
               10  FILLER  PIC X    VALUE "E".
       01  WS-IGRP.
           05  WS-X        USAGE INDEX.
           05  WS-C        PIC X    VALUE "Q".
       01  WS-TAB.
           05  WS-E        PIC X OCCURS 3 TIMES INDEXED BY WS-IX.
       01  WS-K            PIC 9    VALUE 0.
       01  WS-K-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-IX TO 2.
           SET WS-X TO WS-IX.
           INITIALIZE WS-GRP.
           INITIALIZE WS-FGRP.
           INITIALIZE WS-IGRP.
           SET WS-IX TO 1.
           SET WS-IX TO WS-X.
           SET WS-K TO WS-IX.
           DISPLAY "[" WS-GRP "]".
           DISPLAY "[" WS-FGRP "]".
           DISPLAY "[" WS-C "]".
           MOVE WS-K TO WS-K-E
           DISPLAY WS-K-E.
           STOP RUN.
