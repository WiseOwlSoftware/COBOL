      *>--- conformance-case
      *> id: pb5577-validate-default-destination
      *> rules: [FMT-13.18.17.2, SR-13.18.17.3-1, SR-13.18.17.3-2, GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.17.4-3, GR-13.18.17.4-4, FMT-13.18.18.2, SR-13.18.18.3-1, GR-13.18.18.4-1, GR-13.18.18.4-2, GR-13.18.18.4-3, GR-13.18.18.4-4, GR-13.18.18.4-6, GR-14.9.50.4-6, GR-14.9.50.4-7,
      *>    2014-DOC-A.4.13-2, 2014-DOC-A.4.13-3, 2014-FMT-13.16.1,
      *>    2014-GR-13.18.18.3-2, 2014-GR-13.18.18.3-3,
      *>    2014-GR-13.18.17.3-4, 2014-GR-14.9.46.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17 DEFAULT and §2023:13.18.18 DESTINATION
      *> (§2002:13.16.16, §2002:13.16.17), the VALIDATE
      *> statement's stage two, input distribution (§2023:14.9.50.4 GR6b).
      *> A default is established for an elementary item that is invalid
      *> on format, or of usage display or national and all spaces; for an
      *> alphanumeric group whose elementary items are all display, all
      *> spaces and none invalid on format; for a national group that is
      *> all spaces (DEFAULT GR1). The default is literal-1 or identifier-1
      *> (GR2), else the value an INITIALIZE with no REPLACING or VALUE
      *> phrase gives (GR3); DEFAULT NONE leaves every receiver unchanged
      *> (GR4, DESTINATION GR4). Otherwise the item's content is moved
      *> (DESTINATION GR2), to each identifier-1 in the order written, by
      *> the MOVE rules (GR6). The operand itself is unchanged.
      *> Line 1: IN-NUM "12A" is invalid, so its INITIALIZE default 000;
      *> IN-NAME is spaces, so "NONE", the constant-name K-NONE standing
      *> for literal-1 (§2023:13.10.3 SR2); IN-CODE "XY" is invalid, so 42;
      *> IN-SKIP is invalid with DEFAULT NONE, so OUT-SKIP keeps 77.
      *> Line 2: the operand's content is unchanged: [12AXY].
      *> Line 3: G-GRP is spaces (X and A items), its INITIALIZE default is
      *> spaces; G-NGRP holds a numeric item, so no default and its content
      *> "   5" moves; G-NONE is spaces with DEFAULT NONE, so OUT-GN keeps
      *> ".." (DEFAULT GR4: "if the data item contains all spaces", whatever
      *> its subordinates); G-TAB has 3 occurrences when stage one counts them
      *> (§2023:14.9.50.4 GR7c), and its DESTINATION writes OUT-E and then
      *> CNT: 1, the default 7 for the invalid "X", then 2, so [2][2].
      *> Line 4: the national group is spaces, so its INITIALIZE default
      *> ("  " and national zeros 00); N-X is spaces, so its default "QQ";
      *> N-NONE is spaces with DEFAULT NONE, so OUT-NONE keeps "..".
      *> Line 5: N-X "AB" and N-NONE "CD" are valid and not spaces, so
      *> their contents move.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K-NONE      CONSTANT AS "NONE".
       01 IN-REC.
          05 IN-NUM   PIC 9(3) DESTINATION IS OUT-NUM.
          05 IN-NAME  PIC X(4) DEFAULT IS K-NONE DESTINATION OUT-NAME.
          05 IN-CODE  PIC 9(2) DEFAULT 42 DESTINATION OUT-CODE.
          05 IN-SKIP  PIC 9(2) DEFAULT NONE DESTINATION OUT-SKIP.
       01 OUT-REC.
          05 OUT-NUM  PIC 9(3).
          05 OUT-NAME PIC X(4).
          05 OUT-CODE PIC 9(2).
          05 OUT-SKIP PIC 9(2) VALUE 77.
       01 CNT         PIC 9 VALUE 3.
       01 G-REC.
          05 G-GRP DESTINATION IS OUT-GRP.
             10 G-A   PIC X(2).
             10 G-B   PIC A(2).
          05 G-NGRP DEFAULT "ZZZZ" DESTINATION OUT-NGRP.
             10 G-C   PIC X(2).
             10 G-D   PIC 9(2).
          05 G-NONE DEFAULT NONE DESTINATION OUT-GN.
             10 G-F   PIC 9(2).
          05 G-TAB OCCURS 1 TO 3 DEPENDING ON CNT.
             10 G-E   PIC 9 DEFAULT IS DEF-E DESTINATION OUT-E CNT.
       01 DEF-E       PIC 9 VALUE 7.
       01 G-OUT.
          05 OUT-GRP  PIC X(4) VALUE "....".
          05 OUT-NGRP PIC X(4) VALUE "....".
          05 OUT-GN   PIC X(2) VALUE "..".
          05 OUT-E    PIC 9 VALUE 0.
       01 N-REC.
          05 N-GRP GROUP-USAGE NATIONAL DESTINATION OUT-NG.
             10 N-1   PIC N(2).
             10 N-2   PIC 9(2) USAGE NATIONAL.
          05 N-X      PIC N(2) DEFAULT N"QQ" DESTINATION OUT-NX.
          05 N-NONE   PIC X(2) DEFAULT NONE DESTINATION OUT-NONE.
       01 OUT-NG      PIC N(4) VALUE N"....".
       01 OUT-NX      PIC N(2) VALUE N"..".
       01 OUT-NONE    PIC X(2) VALUE "..".
       PROCEDURE DIVISION.
           MOVE "12A    XY" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "[" OUT-NUM "][" OUT-NAME "][" OUT-CODE "]["
                   OUT-SKIP "]"
           DISPLAY "[" IN-NUM IN-CODE "]"
           MOVE SPACES TO G-GRP
           MOVE "   5" TO G-NGRP
           MOVE SPACES TO G-NONE
           MOVE "1" TO G-TAB(1)
           MOVE "X" TO G-TAB(2)
           MOVE "2" TO G-TAB(3)
           VALIDATE G-REC
           DISPLAY "[" OUT-GRP "][" OUT-NGRP "][" OUT-GN "][" OUT-E
                   "][" CNT "]"
           MOVE ALL N" " TO N-GRP
           MOVE N"  " TO N-X
           MOVE "  " TO N-NONE
           VALIDATE N-REC
           DISPLAY "[" OUT-NG "][" OUT-NX "][" OUT-NONE "]"
           MOVE N"AB" TO N-X
           MOVE "CD" TO N-NONE
           VALIDATE N-REC
           DISPLAY "[" OUT-NG "][" OUT-NX "][" OUT-NONE "]"
           STOP RUN.
