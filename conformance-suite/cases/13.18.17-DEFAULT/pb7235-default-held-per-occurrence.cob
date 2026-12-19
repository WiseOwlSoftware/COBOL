      *>--- conformance-case
      *> id: pb7235-default-held-per-occurrence
      *> rules: [GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.64.4-3, GR-13.18.64.4-4, GR-14.9.50.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.4 GR1: when stage one finds an item invalid
      *> on format, "any subsequent reference to that data item during
      *> the execution of the current VALIDATE statement uses the
      *> default value". A DEFAULT identifier that is or names a
      *> VARYING counter gives each occurrence its own default: the
      *> counter's value for that occurrence (§2023:13.18.64.4 GR3,
      *> GR4). Every reference reads the default of the occurrence it
      *> names, whichever stage or occurrence makes it, and stage one's
      *> value stands though stage two later changes the identifier.
      *> Each E below is "x", invalid on format, unless noted.
      *>   - 1: E's defaults are 1, 2, 3. F(K) is INVALID WHEN E(K) = 2:
      *>     only F(2); G is INVALID WHEN E(3) = 3: true; D, before the
      *>     table, is INVALID WHEN E(IX) = 2 with IX 2: true.
      *>     ST-F 0 1 0, ST-G 1, ST-D 1.
      *>   - 2: VALIDATE T(2): only F(2) is processed, and invalid.
      *>   - 3: E2 lies in two tables; its default is K2 of T2, FROM 5:
      *>     E2(2, 1) is 6 (H invalid), E2(1, 2) is 5 (HX valid).
      *>   - 4: X's DESTINATION moves 5 into DEF-T(1) at stage two;
      *>     stage one already gave E3(1) the default DEF-T(1), 7, which
      *>     E3's DESTINATION moves: OUT-T 7 2 9 (E3(2) is "2", valid),
      *>     and DEFS ends 589.
      *>   - 5: E9's DEFAULT E(K) reads E's default where E is invalid
      *>     (§2023:14.9.50.4 GR10's exception) and E's content where
      *>     it is valid: E is x, 4, x, so OUT-T is 1, 4, 3. F9 is
      *>     INVALID WHEN E(K)(1:1) = "3": only F9(3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX         PIC 9 VALUE 2.
       01  DEFS       VALUE "789".
           05  DEF-T  PIC 9 OCCURS 3.
       01  OUT-G.
           05  OUT-T  PIC 9 OCCURS 3.
       01  ST-D       PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR D.
       01  ST-FG.
           05  ST-F   PIC 9 OCCURS 3
                      VALIDATE-STATUS IS 1 WHEN ERROR FOR F.
       01  ST-G       PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR G.
       01  ST-H       PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR H.
       01  ST-HX      PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR HX.
       01  ST-F9G.
           05  ST-F9  PIC 9 OCCURS 3
                      VALIDATE-STATUS IS 1 WHEN ERROR FOR F9.
       01  REC.
           05  D      PIC X INVALID WHEN E(IX) = 2.
           05  T      OCCURS 3 VARYING K.
               10  E  PIC 9 DEFAULT K.
               10  F  PIC X INVALID WHEN E(K) = 2.
           05  G      PIC X INVALID WHEN E(3) = 3.
       01  REC2.
           05  T2     OCCURS 2 VARYING K2 FROM 5.
               10  U  OCCURS 2.
                   15  E2 PIC 9 DEFAULT K2.
           05  H      PIC X INVALID WHEN E2(2, 1) = 6.
           05  HX     PIC X INVALID WHEN E2(1, 2) = 6.
       01  REC3.
           05  X      PIC 9 DESTINATION DEF-T(1).
           05  T3     OCCURS 3 VARYING K3.
               10  E3 PIC 9 DEFAULT DEF-T(K3) DESTINATION OUT-T(K3).
       01  REC4.
           05  T4     OCCURS 3 VARYING K4.
               10  E4 PIC 9 DEFAULT K4.
               10  E9 PIC 9 DEFAULT E4(K4) DESTINATION OUT-T(K4).
               10  F9 PIC X INVALID WHEN E4(K4)(1:1) = "3".
       01  ST-G-E PIC X.
       01  ST-D-E PIC X.
       01  ST-H-E PIC X.
       01  ST-HX-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "dxaxbxcg" TO REC
           MOVE 0 TO ST-D ST-G
           MOVE "000" TO ST-FG
           VALIDATE REC
           MOVE ST-G TO ST-G-E
           MOVE ST-D TO ST-D-E
           DISPLAY "1 ST-F=[" ST-FG "] ST-G=" ST-G-E " ST-D=" ST-D-E
           MOVE "000" TO ST-FG
           VALIDATE T(2)
           DISPLAY "2 ST-F=[" ST-FG "]"
           MOVE "xxxxhh" TO REC2
           MOVE 0 TO ST-H ST-HX
           VALIDATE REC2
           MOVE ST-H TO ST-H-E
           MOVE ST-HX TO ST-HX-E
           DISPLAY "3 ST-H=" ST-H-E " ST-HX=" ST-HX-E
           MOVE "5x2x" TO REC3
           MOVE "000" TO OUT-G
           VALIDATE REC3
           DISPLAY "4 OUT-T=[" OUT-G "] DEFS=" DEFS
           MOVE "xxa4xbxxc" TO REC4
           MOVE "000" TO OUT-G ST-F9G
           VALIDATE REC4
           DISPLAY "5 OUT-T=[" OUT-G "] ST-F9=[" ST-F9G "]"
           STOP RUN.
