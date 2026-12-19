      *>--- conformance-case
      *> id: pb7235-default-read-in-position
      *> rules: [GR-13.18.17.4-1, GR-14.9.50.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.4 GR1: where stage one establishes a default
      *> for an item invalid on format, "any subsequent reference to that
      *> data item during the execution of the current VALIDATE statement
      *> uses the default value rather than the actual content of the
      *> item". A reference in a subscript or a reference modifier is a
      *> reference too, so a condition reads the default there as well.
      *> Each S below is "x", invalid on format.
      *>   - 1: S's default is 2. F reads TB(S): "b", invalid. G reads
      *>     TB(S + 1): "c", invalid. H reads NM(S:1): "q", invalid.
      *>   - 2: S2's defaults are the VARYING counter, 1 and 2. F2(K)
      *>     reads NM(S2(K):1): "p" then "q", so only F2(2) is invalid.
      *>     G2 reads NM(S2(2):S2(1)), "q"; H2 reads NM(S2(1) + 2:1),
      *>     "r": both invalid.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NM         PIC X(3) VALUE "pqr".
       01  ST-F       PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR F.
       01  ST-G       PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR G.
       01  ST-H       PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR H.
       01  ST-F2G.
           05  ST-F2  PIC 9 OCCURS 2
                      VALIDATE-STATUS IS 1 WHEN ERROR FOR F2.
       01  ST-G2      PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR G2.
       01  ST-H2      PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR H2.
       01  REC.
           05  S      PIC 9 DEFAULT 2.
           05  TB     PIC X OCCURS 3.
           05  F      PIC X INVALID WHEN TB(S) = "b".
           05  G      PIC X INVALID WHEN TB(S + 1) = "c".
           05  H      PIC X INVALID WHEN NM(S:1) = "q".
       01  REC2.
           05  TT     OCCURS 2 VARYING K.
               10  S2 PIC 9 DEFAULT K.
               10  F2 PIC X INVALID WHEN NM(S2(K):1) = "q".
           05  G2     PIC X INVALID WHEN NM(S2(2):S2(1)) = "q".
           05  H2     PIC X INVALID WHEN NM(S2(1) + 2:1) = "r".
       01  ST-F-E PIC X.
       01  ST-G-E PIC X.
       01  ST-H-E PIC X.
       01  ST-G2-E PIC X.
       01  ST-H2-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "xabcfgh" TO REC
           MOVE 0 TO ST-F ST-G ST-H
           VALIDATE REC
           MOVE ST-F TO ST-F-E
           MOVE ST-G TO ST-G-E
           MOVE ST-H TO ST-H-E
           DISPLAY "1 ST-F=" ST-F-E " ST-G=" ST-G-E " ST-H=" ST-H-E
           MOVE "x-x-gh" TO REC2
           MOVE "00" TO ST-F2G
           MOVE 0 TO ST-G2 ST-H2
           VALIDATE REC2
           MOVE ST-G2 TO ST-G2-E
           MOVE ST-H2 TO ST-H2-E
           DISPLAY "2 ST-F2=[" ST-F2G "] ST-G2=" ST-G2-E " ST-H2="
               ST-H2-E
           STOP RUN.
