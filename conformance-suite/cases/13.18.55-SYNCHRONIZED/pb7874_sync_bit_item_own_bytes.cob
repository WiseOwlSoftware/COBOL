      *>--- conformance-case
      *> id: pb7874_sync_bit_item_own_bytes
      *> rules: [GR-13.18.55.4-2, GR-13.18.55.4-8, GR-13.18.55.4-6,
      *>    2002-GR-13.16.53.3-1, 2002-GR-13.16.53.3-7,
      *>    2014-GR-13.18.55.3-1, 2014-GR-13.18.55.3-7,
      *>    GR-13.18.55.4-9, DOC-A.1-195, RV-15.14.4-3,
      *>    2002-GR-8.5.1.5.3-p4, 2014-GR-8.5.1.5.3-p4,
      *>    2014-DOC-A.1-177, GR-8.5.1.6.3-p4, GR-8.5.1.6.4-p5,
      *>    2014-RV-15.46.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7874. §2023:13.18.55.4 GR2 (§2002:13.16.53.3 GR1,
      *> §2014:13.18.55.3 GR1): the item is aligned "such that no other
      *> data item occupies any of the byte positions between the
      *> leftmost and rightmost natural boundaries delimiting this data
      *> item", and the unused "portions thereof shall not be used for
      *> any other data item". Every byte is a natural boundary (Annex
      *> A.1 items 195 and 197).
      *> R: A byte 1, B byte 2, C byte 3, X byte 4, D byte 5, E (9
      *> bits) bytes 6 and 7, F1 byte 8. G is the control, three bit
      *> items that share one byte.
      *> W redefines V, of the shape A B C: each of the three items
      *> begins at the first bit of its byte, and GR2 b counts all
      *> three bytes. A store into VB leaves its neighbours alone.
      *> H reads back the record written from R: the same bits in the
      *> same bytes, the last FF bit included.
      *> BG: a bit group "includes" the unused bits of B2 (GR2 a): 16
      *> boolean positions, B1 the first and B2 the ninth. BHG and BH3:
      *> the item after such a group begins at the next byte.
      *> T: each occurrence has its byte (GR8 a; GR7 a at 2002 and
      *> 2014) and TZ the next: 4. U: 1 + 3 occurrences of 2.
      *> OB and OD: OCCURS DEPENDING with 2 occurrences: 3 bytes, 24
      *> boolean positions for the bit group.
      *> The called program has the arguments' areas by reference under
      *> descriptions of the same bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7874A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7874a.txt".
           SELECT H ASSIGN TO "pb7874a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05  FA PIC 1 USAGE BIT.
           05  FB PIC 1(3) USAGE BIT SYNC.
           05  FC PIC 1(2) USAGE BIT.
           05  FX PIC X.
           05  FD1 PIC 1 USAGE BIT SYNC RIGHT.
           05  FE PIC 1(9) USAGE BIT SYNC LEFT.
           05  FF PIC 1 USAGE BIT.
       FD  H.
       01  HR.
           05  HA PIC 1(8) USAGE BIT.
           05  HB PIC 1(8) USAGE BIT.
           05  HC PIC 1(8) USAGE BIT.
           05  HX PIC X.
           05  HD PIC 1(8) USAGE BIT.
           05  HE PIC 1(16) USAGE BIT.
           05  HF PIC 1(8) USAGE BIT.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1 PIC 1 USAGE BIT.
           05  G2 PIC 1 USAGE BIT.
           05  G3 PIC 1 USAGE BIT.
       01  R.
           05  A PIC 1 USAGE BIT VALUE B"1".
           05  B PIC 1(3) USAGE BIT SYNC VALUE B"101".
           05  C PIC 1(2) USAGE BIT VALUE B"11".
           05  X PIC X VALUE "A".
           05  D PIC 1 USAGE BIT SYNC RIGHT VALUE B"1".
           05  E PIC 1(9) USAGE BIT SYNC LEFT
               VALUE B"100000001".
           05  F1 PIC 1 USAGE BIT VALUE B"1".
       01  V.
           05  VA PIC 1 USAGE BIT VALUE B"1".
           05  VB PIC 1(3) USAGE BIT SYNC VALUE B"101".
           05  VC PIC 1(2) USAGE BIT VALUE B"11".
       01  W REDEFINES V.
           05  WA PIC 1(8) USAGE BIT.
           05  WB PIC 1(8) USAGE BIT.
           05  WC PIC 1(8) USAGE BIT.
       01  BG GROUP-USAGE BIT.
           05  B1 PIC 1.
           05  B2 PIC 1 SYNC.
       01  BH.
           05  BHG GROUP-USAGE BIT.
               10  BH1 PIC 1.
               10  BH2 PIC 1 SYNC.
           05  BH3 PIC 1 USAGE BIT.
       01  T.
           05  TE PIC 1(2) USAGE BIT SYNC OCCURS 3.
           05  TZ PIC 1 USAGE BIT.
       01  U.
           05  UZ PIC 1 USAGE BIT.
           05  UT OCCURS 3.
               10  UB PIC 1(2) USAGE BIT SYNC.
               10  UC PIC 1 USAGE BIT.
       01  N PIC 9 VALUE 2.
       01  I PIC 9.
       01  L PIC 99.
       01  M PIC 99.
       01  OD.
           05  OA PIC 1 USAGE BIT.
           05  OT PIC 1(2) USAGE BIT SYNC
               OCCURS 1 TO 4 DEPENDING ON N.
       01  OB GROUP-USAGE BIT.
           05  OBA PIC 1.
           05  OBT PIC 1(2) SYNC OCCURS 1 TO 4 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION BYTE-LENGTH(R) TO L.
           MOVE FUNCTION BYTE-LENGTH(G) TO M.
           DISPLAY "R=" L " G=" M.
           DISPLAY A " " B " " C " " X " " D " " E " " F1.
           MOVE FUNCTION BYTE-LENGTH(V) TO L.
           DISPLAY "V=" L " " WA " " WB " " WC.
           MOVE B"010" TO VB.
           DISPLAY VA " " VB " " VC " " WA " " WB(1:3) " " WC.
           OPEN OUTPUT F.
           MOVE R TO FR.
           WRITE FR.
           CLOSE F.
           OPEN INPUT H.
           READ H.
           MOVE FUNCTION BYTE-LENGTH(FR) TO L.
           DISPLAY "F=" L " " HA(1:1) " " HB(1:3) " " HC(1:2) " " HX.
           DISPLAY HD(1:1) " " HE(1:9) " " HF(1:1).
           CLOSE H.
           MOVE FUNCTION BYTE-LENGTH(BG) TO L.
           MOVE FUNCTION LENGTH(BG) TO M.
           DISPLAY "BG=" L " " M.
           MOVE B"1000000010000000" TO BG.
           DISPLAY BG " " B1 B2.
           MOVE B"0" TO B2.
           DISPLAY BG " " B1 B2.
           MOVE FUNCTION BYTE-LENGTH(BH) TO L.
           DISPLAY "BH=" L.
           MOVE FUNCTION BYTE-LENGTH(T) TO L.
           MOVE B"01" TO TE(1).
           MOVE B"10" TO TE(2).
           MOVE B"11" TO TE(3).
           MOVE B"0" TO TZ.
           DISPLAY "T=" L " " TE(1) " " TE(2) " " TE(3) " " TZ.
           MOVE FUNCTION BYTE-LENGTH(U) TO L.
           MOVE B"1" TO UZ.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               MOVE B"10" TO UB(I)
               MOVE B"1" TO UC(I)
           END-PERFORM.
           MOVE B"01" TO UB(2).
           DISPLAY "U=" L " " UZ " " UB(1) UC(1) " " UB(2) UC(2)
               " " UB(3) UC(3).
           MOVE FUNCTION BYTE-LENGTH(OD) TO L.
           MOVE FUNCTION LENGTH(OB) TO M.
           DISPLAY "OD=" L " OB=" M.
           CALL "PB7874B" USING R BG.
           DISPLAY A " " B " " C " " X " " D " " E " " F1.
           DISPLAY B1 " " B2.
           STOP RUN.
       END PROGRAM PB7874A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7874B.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LR.
           05  LA PIC 1 USAGE BIT.
           05  LB PIC 1(3) USAGE BIT SYNC.
           05  LC PIC 1(2) USAGE BIT SYNC.
           05  LX PIC X.
           05  LD PIC 1 USAGE BIT SYNC.
           05  LE PIC 1(9) USAGE BIT SYNC.
           05  LF PIC 1 USAGE BIT.
       01  LG GROUP-USAGE BIT.
           05  L1 PIC 1.
           05  L2 PIC 1 SYNC.
       PROCEDURE DIVISION USING LR LG.
       SUBP.
           DISPLAY LA " " LB " " LC " " LX " " LD " " LE " " LF.
           MOVE B"0" TO LA.
           MOVE B"011" TO LB.
           MOVE B"01" TO LC.
           MOVE "Q" TO LX.
           MOVE B"000010001" TO LE.
           MOVE B"0" TO L1.
           MOVE B"1" TO L2.
           GOBACK.
       END PROGRAM PB7874B.
