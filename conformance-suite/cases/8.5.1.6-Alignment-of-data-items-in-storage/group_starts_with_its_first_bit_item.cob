      *>--- conformance-case
      *> id: group_starts_with_its_first_bit_item
      *> rules: [GR-8.5.1.6.3-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.6.3: "The alignment of the start of a group item
      *> and the alignment of the first item within that group, when
      *> the first item is a bit data item, are at the same bit
      *> position in storage." The groups G and H begin with the bit
      *> item B1. The based record R, which holds them, takes the
      *> address of the character item X, as does the level 1 bit item
      *> E, which begins at the first bit of that byte. So the first
      *> three bits of E are B1 and the next four are B2, which follows
      *> B1 at the next bit position; and the group H, moved to the
      *> group K, brings both.
      *> Fails if B1 begins at another bit than its groups: E, or the
      *> group that receives H, then holds other digits for it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BBIT5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE SPACE.
       01  E PIC 1(7) USAGE BIT BASED.
       01  R BASED.
           05  G.
               10  H.
                   15  B1 PIC 1(3) USAGE BIT.
                   15  B2 PIC 1(4) USAGE BIT.
       01  K.
           05  K1 PIC 1(3) USAGE BIT.
           05  K2 PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-P.
           SET ADDRESS OF E TO ADDRESS OF X
           SET ADDRESS OF R TO ADDRESS OF X
           MOVE B"0111001" TO E
           IF B1 = B"011" AND B2 = B"1001" DISPLAY "1 ALIGNED"
           ELSE DISPLAY "1 MISALIGNED" END-IF
           MOVE B"101" TO B1
           MOVE B"0010" TO B2
           IF E = B"1010010" DISPLAY "2 ALIGNED"
           ELSE DISPLAY "2 MISALIGNED" END-IF
           MOVE H TO K
           IF K1 = B"101" AND K2 = B"0010" DISPLAY "3 ALIGNED"
           ELSE DISPLAY "3 MISALIGNED" END-IF
           STOP RUN.
