      *>--- conformance-case
      *> id: pb7265_renames_bit_window
      *> rules: [GR-13.18.45.4-2, SR-13.18.45.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7265 - a RENAMES THROUGH alias over USAGE BIT items
      *> is the storage those items occupy, read and written as bytes.
      *> THE RULE (cite.py --check, each OK):
      *>   §2023:13.18.45.4 GR2 (§2002:13.16.43.3 GR2) "When the THROUGH
      *>     phrase is specified, data-name-1 defines an alphanumeric
      *>     group item that includes all elementary items starting with
      *>     data-name-2".
      *>   §2002:8.5.1.5.3 a bit item after a bit item of the same level
      *>     is aligned "at the next bit position in storage", every
      *>     other item on a byte; the bits that complete a byte before
      *>     the next item "are implicitly described as a filler
      *>     elementary bit data item of the necessary number of bits".
      *>   §2023:13.18.45.3 SR10 (§2002:13.16.43.2 SR9) the area "shall
      *>     define an integral number of bytes" (a count of bytes, not
      *>     a byte boundary: RQ starts at bit 4 of Q).
      *> EXPECTED:
      *>   R1 (B1 THRU B2) is the byte 1010 0101, so MOVE R1 TO REC2
      *>   gives C1 = 1010, C2 = 0101.
      *>   R2 (A0 THRU B4) is "A", 1010 0101, "Z", 111 00001, so its
      *>   move to REC3 of the same layout gives A 1010 0101 Z 11100001.
      *>   RQ (Q2 THRU Q3) is the 8 bits from bit 4 of Q, 0010 0100.
      *>   MOVE REC2 TO RQ writes 1010 0101 over Q2 and Q3 and leaves
      *>   Q1 and Q4: 0001 1010 0101 1000.
      *>   MOVE REC3 TO R2, REC3 then holding "B" 0000 0101 "Y"
      *>   11100001, gives A0 = B, B1 = 0000, B2 = 0101, A1 = Y,
      *>   B3 = 111, B4 = 00001; R1 is then 0000 0101, and after
      *>   MOVE REC2 TO R1 it equals REC2.
      *>   RFL (F0 THRU F2) is "M", F1 with its five filler bits, "N":
      *>   3 bytes. MOVE H TO RFL with H = "M" 11111111 "N" gives
      *>   F1 = 111, and RFL read back into H gives M11111111N, the
      *>   filler bits being storage of the group the alias covers (the
      *>   fillers' initial content is not tested).
      *>   The alias is its area's bytes, so FUNCTION LENGTH gives
      *>   R1 1, R2 4, RQ 1, RFL 3 (§2002:15.39.3 RV3: "the length of
      *>   argument-1 in alphanumeric character positions").
      *>   RT (T1 THRU T2) lies in BG, a GROUP-USAGE BIT group that
      *>   follows the bit item P and so begins at bit 2 of S's first
      *>   byte (§2002:8.5.1.5.3 "a bit group item immediately
      *>   following ... elementary bit data item of the same level"):
      *>   RT is the 8 bits 01 101010, and MOVE B"11110000" (through
      *>   G8) TO RT gives T1 = 11, T2 = 110000, P and SQ unchanged.
      *> Each leg can fail: an alias composed of the bit items' one
      *> character per boolean position moves the characters "1" and
      *> "0" (C1 = 0011, C2 = 0001), and an alias cut at byte offsets
      *> loses a window that starts inside a byte.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7265RB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A0 PIC X VALUE "A".
          05 B1 PIC 1(4) USAGE BIT VALUE B"1010".
          05 B2 PIC 1(4) USAGE BIT VALUE B"0101".
          05 A1 PIC X VALUE "Z".
          05 B3 PIC 1(3) USAGE BIT VALUE B"111".
          05 B4 PIC 1(5) USAGE BIT VALUE B"00001".
       66 R1 RENAMES B1 THRU B2.
       66 R2 RENAMES A0 THRU B4.
       01 Q.
          05 Q1 PIC 1(4) USAGE BIT VALUE B"0001".
          05 Q2 PIC 1(4) USAGE BIT VALUE B"0010".
          05 Q3 PIC 1(4) USAGE BIT VALUE B"0100".
          05 Q4 PIC 1(4) USAGE BIT VALUE B"1000".
       66 RQ RENAMES Q2 THRU Q3.
       01 F.
          05 F0 PIC X VALUE "M".
          05 F1 PIC 1(3) USAGE BIT VALUE B"101".
          05 F2 PIC X VALUE "N".
       66 RFL RENAMES F0 THRU F2.
       01 S.
          05 P PIC 1(2) USAGE BIT VALUE B"11".
          05 BG GROUP-USAGE BIT.
             10 T1 PIC 1(2) VALUE B"01".
             10 T2 PIC 1(6) VALUE B"101010".
          05 SQ PIC X VALUE "Q".
       66 RT RENAMES T1 THRU T2.
       01 REC2.
          05 C1 PIC 1(4) USAGE BIT.
          05 C2 PIC 1(4) USAGE BIT.
       01 REC3.
          05 D0 PIC X.
          05 D1 PIC 1(4) USAGE BIT.
          05 D2 PIC 1(4) USAGE BIT.
          05 D3 PIC X.
          05 D4 PIC 1(8) USAGE BIT.
       01 G8.
          05 G1 PIC 1(8) USAGE BIT.
       01 H.
          05 H0 PIC X.
          05 H1 PIC 1(8) USAGE BIT.
          05 H2 PIC X.
       01 L1 PIC 9.
       01 L2 PIC 9.
       01 L3 PIC 9.
       01 L4 PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE R1 TO REC2
           DISPLAY C1 " " C2
           MOVE R2 TO REC3
           DISPLAY D0 " " D1 " " D2 " " D3 " " D4
           MOVE RQ TO G8
           DISPLAY G1
           MOVE REC2 TO RQ
           DISPLAY Q1 " " Q2 " " Q3 " " Q4
           MOVE "B" TO D0
           MOVE B"0000" TO D1
           MOVE "Y" TO D3
           MOVE REC3 TO R2
           DISPLAY A0 " " B1 " " B2 " " A1 " " B3 " " B4
           MOVE R1 TO G8
           DISPLAY G1
           MOVE REC2 TO R1
           IF R1 = REC2
               DISPLAY "R1 = REC2"
           ELSE
               DISPLAY "R1 NOT = REC2"
           END-IF
           MOVE "M" TO H0
           MOVE B"11111111" TO H1
           MOVE "N" TO H2
           MOVE H TO RFL
           DISPLAY F1
           MOVE SPACES TO H
           MOVE RFL TO H
           DISPLAY H0 H1 H2
           MOVE FUNCTION LENGTH(R1) TO L1
           MOVE FUNCTION LENGTH(R2) TO L2
           MOVE FUNCTION LENGTH(RQ) TO L3
           MOVE FUNCTION LENGTH(RFL) TO L4
           DISPLAY L1 " " L2 " " L3 " " L4
           MOVE RT TO G8
           DISPLAY G1
           MOVE B"11110000" TO G1
           MOVE G8 TO RT
           DISPLAY P " " T1 " " T2 " " SQ
           STOP RUN.
