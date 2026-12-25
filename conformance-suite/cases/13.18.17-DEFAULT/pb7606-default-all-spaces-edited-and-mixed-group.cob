      *>--- conformance-case
      *> id: pb7606-default-all-spaces-edited-and-mixed-group
      *> rules: [GR-13.18.17.4-1, GR-13.18.17.4-4, GR-13.18.18.4-2,
      *>    GR-13.18.18.4-3, GR-13.18.18.4-4, SR-8.10-T2.29,
      *>    2014-GR-13.18.18.3-3, 2014-GR-13.18.18.3-4,
      *>    2014-GR-13.18.17.3-1, 2014-GR-13.18.17.3-4,
      *>    2002-GR-13.16.16.3-1, 2002-GR-13.16.16.3-4,
      *>    2002-GR-13.16.17.3-3, 2002-GR-13.16.17.3-4,
      *>    2002-SR-8.10-T1.35, 2014-SR-8.10-T1.47]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.17.4 GR1 (§2002:13.16.16.3 GR1) establishes a
      *> default value "a) In the case of an elementary data item, if
      *> the item's associated internal indicator is set to invalid on
      *> format, or the item is implicitly or explicitly of usage
      *> display or national and contains all spaces", whatever its
      *> category, and "b) In the case of an alphanumeric group ... if
      *> all the item's subordinate elementary data items are
      *> implicitly or explicitly of usage display and contain all
      *> spaces, and none of their associated internal indicators is
      *> set to invalid on format". DESTINATION then moves the default
      *> value (§2023:13.18.18.4 GR3), or with DEFAULT NONE leaves the
      *> destination unchanged (GR4, and §2023:13.18.17.4 GR4); with no
      *> default it moves the content (§2023:13.18.18.4 GR2).
      *> Every input item but IN9 holds all spaces.
      *>   E1 PIC ZZZ DEFAULT 7: all spaces is the valid zero image of
      *>     ZZZ, and the item is display and all spaces (a), so D1
      *>     (PIC 999) takes 7: [007].
      *>   E2 PIC ZZZ DEFAULT NONE: a default is assigned and NONE is
      *>     specified, so D2 keeps [---].
      *>   G1 (XX, ZZ): both display, all spaces, ZZ valid on format
      *>     (b): DG takes [ABCD].
      *>   G2 (XX, 99): spaces are invalid on format for 99, so no
      *>     default (b) and DH takes the content, [    ].
      *>   G3 (XX, 9B9): an all-spaces 9B9 is no image its PICTURE
      *>     admits, so again no default: DN [     ].
      *>   G4 (XX, ZZ OCCURS 2): b) holds: D4 [ABCDEF].
      *>   G5 (XX, 9B9 OCCURS 2): no default: D5 [        ].
      *>   G6 (XX, 99) DEFAULT NONE: the group contains all spaces
      *>     (§2023:13.18.17.4 GR4), so D6 keeps [----].
      *>   G7 (XX, 99) DEFAULT NONE holds ABXY: G7B is invalid on
      *>     format, but the group is neither elementary nor all
      *>     spaces, so its DESTINATION is not ignored: D7 [ABXY].
      *> WHY IT CAN FAIL. A default tested for spaces only in the
      *> alphanumeric and national categories leaves E1 and G1 without
      *> one (D1 [000] or spaces moved, DG and D4 spaces) and moves
      *> E2's spaces over D2 (kb/Work PB7606); a group arm that admits
      *> every display subordinate gives DN and D5 their defaults.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFEDGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 999 VALUE 999.
       01 D1X REDEFINES D1 PIC XXX.
       01 D2 PIC XXX VALUE '---'.
       01 DG PIC X(4) VALUE '----'.
       01 DH PIC X(4) VALUE '----'.
       01 DN PIC X(5) VALUE '-----'.
       01 D4 PIC X(6) VALUE '------'.
       01 D5 PIC X(8) VALUE '--------'.
       01 D6 PIC X(4) VALUE '----'.
       01 D7 PIC X(4) VALUE '----'.
       01 IN1.
          05 E1 PIC ZZZ DEFAULT 7 DESTINATION D1.
       01 IN2.
          05 E2 PIC ZZZ DEFAULT NONE DESTINATION D2.
       01 IN3.
          05 G1 DEFAULT 'ABCD' DESTINATION DG.
             10 G1A PIC XX.
             10 G1B PIC ZZ.
       01 IN4.
          05 G2 DEFAULT 'ABCD' DESTINATION DH.
             10 G2A PIC XX.
             10 G2B PIC 99.
       01 IN5.
          05 G3 DEFAULT 'ABCDE' DESTINATION DN.
             10 G3A PIC XX.
             10 G3B PIC 9B9.
       01 IN6.
          05 G4 DEFAULT 'ABCDEF' DESTINATION D4.
             10 G4A PIC XX.
             10 G4T PIC ZZ OCCURS 2.
       01 IN7.
          05 G5 DEFAULT 'ABCDEFGH' DESTINATION D5.
             10 G5A PIC XX.
             10 G5T PIC 9B9 OCCURS 2.
       01 IN8.
          05 G6 DEFAULT NONE DESTINATION D6.
             10 G6A PIC XX.
             10 G6B PIC 99.
       01 IN9.
          05 G7 DEFAULT NONE DESTINATION D7.
             10 G7A PIC XX.
             10 G7B PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO IN1 IN2 IN3 IN4 IN5 IN6 IN7 IN8
           VALIDATE IN1
           VALIDATE IN2
           VALIDATE IN3
           VALIDATE IN4
           VALIDATE IN5
           VALIDATE IN6
           VALIDATE IN7
           VALIDATE IN8
           MOVE 'ABXY' TO IN9
           VALIDATE IN9
           DISPLAY "[" D1X "][" D2 "][" DG "][" DH "]"
           DISPLAY "[" DN "][" D4 "][" D5 "][" D6 "]"
           DISPLAY "[" D7 "]"
           STOP RUN.
