      *>--- conformance-case
      *> id: g2-gu-bit-group-ws-and-cd
      *> rules: [GR-13.18.29.4-1, SR-13.18.29.3-2, 2002-SR-13.16.27.2-1,
      *>    2002-SR-13.16.27.2-2, 2002-GR-13.16.27.3-1,
      *>    2014-GR-13.18.29.3-1, 2014-GR-13.18.29.3-3,
      *>    2014-FMT-13.18.29.1, 2002-GR-13.16.27.3-3,
      *>    2002-FMT-13.16.27.1, GR-13.18.29.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> One record in working-storage (W lines).
      *> §2002:13.16.27.2 SR1 - GROUP-USAGE on group items that are not
      *>   strongly typed (G and its subordinate group SG) is accepted.
      *> §2002:13.16.27.2 SR2 - "USAGE BIT is implied for the subject
      *>   of the entry": A and B carry no USAGE clause yet are bit items
      *>   (§2002:13.16.58.3 GR1); C is explicitly USAGE BIT; SG is
      *>   explicitly GROUP-USAGE BIT.
      *> §2002:13.16.27.3 GR1b - G is treated as an elementary PIC 1(12)
      *>   boolean item: B"101" pads with zeros on the right, a 14-bit
      *>   literal truncates on the right (§2002:14.5.8), G sends to and
      *>   receives from a PIC 1(12) item, and compares as one item.
      *> §2002:13.16.27.3 GR1a/GR1c - G is a bit group; A, B, C sit at
      *>   the next bit position (§2002:8.5.1.5.3), so A/B/C take bits
      *>   1-3, 4-8, 9-12 (SUB lines); LENGTH 12 in boolean positions
      *>   (§2002:15.39.3 RV1). (How many bits make a byte, and so
      *>   BYTE-LENGTH and the length of an alphanumeric group of bit
      *>   items, is the implementor's, so neither is shown, and GR3's
      *>   group WBG is declared only.)
      *> §2002:13.16.27.2 SR2 implicit leg - WSG2 is a group subordinate
      *>   to the bit group WG2 with no GROUP-USAGE clause, so GROUP-USAGE
      *>   BIT is implied for it (§2002:13.14.3 GR1): it is a bit group,
      *>   LENGTH 05 boolean positions (§2002:15.39.3 RV1); as a bit group
      *>   following the bit item WA2 at the same level it starts at the
      *>   next bit position (§2002:8.5.1.5.3). An alphanumeric WSG2
      *>   would give another LEN-SG2.
      *> Any leg wrong prints BAD or a different length.
      *> §2023:13.18.29.3 SR2 and §2023:13.18.29.4 GR1 keep the rules,
      *> a) to c). Fails if a bit group is filled, truncated, compared
      *> or measured other than as one boolean item of its bits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GU01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  T12  PIC 1(12) USAGE BIT.
       77  WLEN PIC 99.
       77  WLENX REDEFINES WLEN PIC XX.
       01  WREC.
           05 WG GROUP-USAGE BIT.
              10 WA PIC 1(3).
              10 WB PIC 1(5).
              10 WSG GROUP-USAGE BIT.
                 15 WC PIC 1(4) USAGE BIT.
           05 WBG USAGE BIT.
              10 WBA PIC 1(5).
              10 WBB PIC 1(7).
           05 WX PIC X(2).
           05 WG2 GROUP-USAGE BIT.
              10 WA2 PIC 1(3).
              10 WSG2.
                 15 WC2 PIC 1(5).
       PROCEDURE DIVISION.
      *> working-storage record
           MOVE B"101" TO WG
           IF WG = B"101000000000" DISPLAY "W M1 PAD OK"
           ELSE DISPLAY "W M1 PAD BAD" END-IF
           IF WA = B"101" AND WB = B"00000" AND WC = B"0000"
              DISPLAY "W M1 SUB OK"
           ELSE DISPLAY "W M1 SUB BAD" END-IF
           MOVE B"11110000111101" TO WG
           IF WG = B"111100001111" DISPLAY "W M2 TRUNC OK"
           ELSE DISPLAY "W M2 TRUNC BAD" END-IF
           IF WA = B"111" AND WB = B"10000" AND WC = B"1111"
              DISPLAY "W M2 SUB OK"
           ELSE DISPLAY "W M2 SUB BAD" END-IF
           MOVE WG TO T12
           IF T12 = B"111100001111" DISPLAY "W M3 SEND OK"
           ELSE DISPLAY "W M3 SEND BAD" END-IF
           MOVE B"1" TO T12
           MOVE T12 TO WG
           IF WG = B"100000000000" DISPLAY "W M4 RECV OK"
           ELSE DISPLAY "W M4 RECV BAD" END-IF
           MOVE FUNCTION LENGTH(WG) TO WLEN
           DISPLAY "W LEN-G=" WLENX
           MOVE FUNCTION LENGTH(WSG2) TO WLEN
           DISPLAY "W LEN-SG2=" WLENX
           STOP RUN.
