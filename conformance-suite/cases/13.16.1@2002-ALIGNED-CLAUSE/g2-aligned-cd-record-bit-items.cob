      *>--- conformance-case
      *> id: g2-aligned-cd-record-bit-items
      *> rules: [2002-SR-13.16.1.2-1, 2002-GR-13.16.1.3-2,
      *>    2002-FMT-13.16.1.1, 2002-GR-13.16.1.3-1, 2002-GR-13.16.1.3-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.1.2 SR1 - "The ALIGNED clause may be specified
      *> only for a bit group item or an elementary bit data item."
      *> Here it is written on elementary bit items (B2, T) and on a
      *> bit group (BSUB) in record description entries that follow a
      *> CD entry; §2002:A.1.1.2 makes those records "a set of data
      *> description entries" of 13.14, so SR1 grants the form there.
      *> The program must be ACCEPTED (its refusal sibling is
      *> g2-aligned-cd-record-non-bit).
      *> §2002:13.16.1.3 GR2 - "An ALIGNED clause specified for a
      *> multiple-occurrence data item applies to each occurrence of
      *> that item."  §2002:13.16.1.3 GR1 puts the subject "on the
      *> first bit of the first available byte boundary".
      *> Derivation (§2002:8.5.1.5.3): the number of bits of a byte
      *> is the implementor's, so each record is a bit group, whose
      *> LENGTH is in boolean positions, with no filler at its end,
      *> and the lengths are compared with each other. K is the
      *> bits of a byte; the sums hold for a byte of 4 bits or
      *> more:
      *> ALIGNGRP: one bit, filler to the byte boundary, one bit
      *> ALIGNED: K + 1. Without ALIGNED it is 2, and K is 1.
      *> TBLALIGN: each of the 3 occurrences of T, 4 bits, starts a
      *> byte (GR2): 2 K + 4. A GR2 that aligned only the first
      *> gives 12.
      *> TBLPLAIN, without ALIGNED: each occurrence is at the next
      *> bit position (GR3): 12.
      *> BGRP: BA 3 bits, filler to the byte boundary, BSUB ALIGNED
      *> 2 bits: K + 2. Without ALIGNED it is 5.
      *> The CD's records implicitly redefine one area (§2002:A.1.1.2),
      *> so each record is set and checked before the next is used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALG01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N2 PIC 999.
       01  K  PIC 999.
       01  N2-E PIC Z9.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       01  ALIGNGRP GROUP-USAGE IS BIT.
           05 B1 PIC 1 USAGE BIT.
           05 B2 PIC 1 USAGE BIT ALIGNED.
       01  TBLALIGN GROUP-USAGE IS BIT.
           05 T PIC 1(4) USAGE BIT OCCURS 3 ALIGNED.
       01  TBLPLAIN GROUP-USAGE IS BIT.
           05 U PIC 1(4) USAGE BIT OCCURS 3.
       01  BGRP GROUP-USAGE IS BIT.
           05 BA PIC 1(3) USAGE BIT.
           05 BSUB ALIGNED.
              10 BB PIC 1(2) USAGE BIT.
       PROCEDURE DIVISION.
       P-PARA.
           MOVE FUNCTION LENGTH(ALIGNGRP) TO N2
           SUBTRACT 1 FROM N2 GIVING K
           IF K > 1
               DISPLAY "ALIGNED OK"
           ELSE
               DISPLAY "ALIGNED WRONG"
           END-IF
           MOVE FUNCTION LENGTH(TBLALIGN) TO N2
           IF N2 = 2 * K + 4
               DISPLAY "TABLE OK"
           ELSE
               DISPLAY "TABLE WRONG"
           END-IF
           MOVE FUNCTION LENGTH(TBLPLAIN) TO N2
           MOVE N2 TO N2-E
           DISPLAY "NOTABLE=" N2-E
           MOVE FUNCTION LENGTH(BGRP) TO N2
           IF N2 = K + 2
               DISPLAY "BITGROUP OK"
           ELSE
               DISPLAY "BITGROUP WRONG"
           END-IF
           MOVE B"1" TO B1
           MOVE B"0" TO B2
           IF B1 = B"1" AND B2 = B"0"
               DISPLAY "B1 B2 OK"
           ELSE
               DISPLAY "B1 B2 WRONG"
           END-IF
           MOVE B"1000" TO T(1)
           MOVE B"0100" TO T(2)
           MOVE B"0010" TO T(3)
           IF T(1) = B"1000" AND T(2) = B"0100" AND T(3) = B"0010"
               DISPLAY "T OK"
           ELSE
               DISPLAY "T WRONG"
           END-IF
           STOP RUN.
