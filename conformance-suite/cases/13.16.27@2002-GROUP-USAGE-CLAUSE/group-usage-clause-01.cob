      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-group-usage-national-cd
      *> rules: [2002-GR-13.16.27.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> A GROUP-USAGE NATIONAL record under an output CD (record
      *> entries there are data description entries, §2002:A.1.1.2).
      *> §2002:13.16.27.3 GR2 - CDREC and its subordinate group G1
      *> (implicitly GROUP-USAGE NATIONAL, 13.16.27.2 SR3) are
      *> national groups, "treated as though it were an elementary
      *> data item of usage national ... described with PICTURE
      *> N(m)": G1 as N(4), CDREC as N(5). MOVE treats national
      *> groups as elementary items (§2002:14.8.24.3 GR2), so the
      *> 14.5.8 rule 5 alignment of a national receiver applies:
      *>   MOVE N"ABCDEF" TO G1 - truncated on the right: N1 = N"AB",
      *>     N2 = N"CD"                              -> TRUNC OK
      *>   MOVE N"AB" TO G1 - national space fill:   -> PAD OK
      *>     N2 = N"  "; an alphanumeric group move would put
      *>     alphanumeric spaces into the national positions.
      *>   G1 = N"AB" - a national comparison of the group as an
      *>     N(4) item (N"AB" padded with national spaces) -> CMP OK
      *>   FUNCTION LENGTH counts national character positions for a
      *>   national group (§2002:15.39.3 RV2): G1 4, CDREC 5
      *>                                             -> LEN 04 05
      *> Fails if a national group moves or compares as an
      *> alphanumeric group. COBOL0903 (the communication facility
      *> is obsolete) is a warning, not a refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GRU01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L1 PIC 99.
       01  L2 PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC GROUP-USAGE NATIONAL.
           05 G1.
              10 N1 PIC N(2).
              10 N2 PIC N(2).
           05 N3 PIC N(1).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"ABCDEF" TO G1
           IF N1 = N"AB" AND N2 = N"CD"
               DISPLAY "TRUNC OK"
           ELSE
               DISPLAY "TRUNC BAD"
           END-IF
           MOVE N"AB" TO G1
           IF N1 = N"AB" AND N2 = N"  "
               DISPLAY "PAD OK"
           ELSE
               DISPLAY "PAD BAD"
           END-IF
           IF G1 = N"AB"
               DISPLAY "CMP OK"
           ELSE
               DISPLAY "CMP BAD"
           END-IF
           MOVE FUNCTION LENGTH (G1) TO L1
           MOVE FUNCTION LENGTH (CDREC) TO L2
           DISPLAY "LEN " L1 " " L2
           GOBACK.
       END PROGRAM G2GRU01.
      *>--- test
      *> id: g2-gu-cd-elementary-subject
      *> rules: [2002-SR-13.16.27.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.27.2 SR1 - "may be specified only if the subject of
      *> the entry is a group item". CE, an elementary PIC N(4) entry of
      *> a record after a CD (§2002:A.1.1.2), writes GROUP-USAGE NATIONAL.
      *> Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GU02.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 CQ PIC X(12).
           05 CE PIC N(4) GROUP-USAGE NATIONAL.
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: g2-gu-bit-group-ws-and-cd
      *> rules: [2002-SR-13.16.27.2-1, 2002-SR-13.16.27.2-2, 2002-GR-13.16.27.3-1, 2002-GR-13.16.27.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> One record twice: in working-storage (W lines) and as a record
      *> description entry after an OUTPUT CD (C lines, §2002:A.1.1.2).
      *> §2002:13.16.27.2 SR1 - GROUP-USAGE on group items that are not
      *>   strongly typed (G and its subordinate group SG) is accepted.
      *> §2002:13.16.27.2 SR2 - "USAGE BIT is implied for the subject
      *>   of the entry": A and B carry no USAGE clause yet are bit items
      *>   (§2002:13.16.58.3 GR1), so G packs into 2 bytes; C is
      *>   explicitly USAGE BIT; SG is explicitly GROUP-USAGE BIT.
      *> §2002:13.16.27.3 GR1b - G is treated as an elementary PIC 1(12)
      *>   boolean item: B"101" pads with zeros on the right, a 14-bit
      *>   literal truncates on the right (§2002:14.5.8), G sends to and
      *>   receives from a PIC 1(12) item, and compares as one item.
      *> §2002:13.16.27.3 GR1a/GR1c - G is a bit group; A, B, C sit at
      *>   the next bit position (§2002:8.5.1.5.3), so A/B/C take bits
      *>   1-3, 4-8, 9-12 (SUB lines); LENGTH 12 in boolean positions
      *>   (§2002:15.39.3 RV1); BYTE-LENGTH 02 (§2002:15.12.3 RV4).
      *> §2002:13.16.27.3 GR3 - BG holds the same 12 bits with no
      *>   GROUP-USAGE: an alphanumeric group, so LENGTH counts
      *>   alphanumeric positions rounded up (§2002:15.39.3 RV3, RV6):
      *>   02, not 12.
      *> §2002:13.16.27.2 SR2 implicit leg - WSG2 is a group subordinate
      *>   to the bit group WG2 with no GROUP-USAGE clause, so GROUP-USAGE
      *>   BIT is implied for it (§2002:13.14.3 GR1): it is a bit group,
      *>   LENGTH 05 boolean positions (§2002:15.39.3 RV1); as a bit group
      *>   following the bit item WA2 at the same level it starts at the
      *>   next bit position (§2002:8.5.1.5.3), so WG2 is 3+5 = 8 bits,
      *>   BYTE-LENGTH 01 (§2002:15.12.3 RV1). An alphanumeric WSG2 would
      *>   give LEN-SG2=01 and BYTES-G2=02.
      *> Any leg wrong prints BAD or a different length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GU01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  T12  PIC 1(12) USAGE BIT.
       77  WLEN PIC 99.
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
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 CG GROUP-USAGE BIT.
              10 CA PIC 1(3).
              10 CB PIC 1(5).
              10 CSG GROUP-USAGE BIT.
                 15 CC PIC 1(4) USAGE BIT.
           05 CBG USAGE BIT.
              10 CBA PIC 1(5).
              10 CBB PIC 1(7).
           05 CX PIC X(2).
           05 CG2 GROUP-USAGE BIT.
              10 CA2 PIC 1(3).
              10 CSG2.
                 15 CC2 PIC 1(5).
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
           DISPLAY "W LEN-G=" WLEN
           MOVE FUNCTION BYTE-LENGTH(WG) TO WLEN
           DISPLAY "W BYTES-G=" WLEN
           MOVE FUNCTION LENGTH(WBG) TO WLEN
           DISPLAY "W LEN-BG=" WLEN
           MOVE FUNCTION LENGTH(WSG2) TO WLEN
           DISPLAY "W LEN-SG2=" WLEN
           MOVE FUNCTION BYTE-LENGTH(WG2) TO WLEN
           DISPLAY "W BYTES-G2=" WLEN
      *> the same record under the CD
           MOVE B"101" TO CG
           IF CG = B"101000000000" DISPLAY "C M1 PAD OK"
           ELSE DISPLAY "C M1 PAD BAD" END-IF
           IF CA = B"101" AND CB = B"00000" AND CC = B"0000"
              DISPLAY "C M1 SUB OK"
           ELSE DISPLAY "C M1 SUB BAD" END-IF
           MOVE B"11110000111101" TO CG
           IF CG = B"111100001111" DISPLAY "C M2 TRUNC OK"
           ELSE DISPLAY "C M2 TRUNC BAD" END-IF
           IF CA = B"111" AND CB = B"10000" AND CC = B"1111"
              DISPLAY "C M2 SUB OK"
           ELSE DISPLAY "C M2 SUB BAD" END-IF
           MOVE CG TO T12
           IF T12 = B"111100001111" DISPLAY "C M3 SEND OK"
           ELSE DISPLAY "C M3 SEND BAD" END-IF
           MOVE B"1" TO T12
           MOVE T12 TO CG
           IF CG = B"100000000000" DISPLAY "C M4 RECV OK"
           ELSE DISPLAY "C M4 RECV BAD" END-IF
           MOVE FUNCTION LENGTH(CG) TO WLEN
           DISPLAY "C LEN-G=" WLEN
           MOVE FUNCTION BYTE-LENGTH(CG) TO WLEN
           DISPLAY "C BYTES-G=" WLEN
           MOVE FUNCTION LENGTH(CBG) TO WLEN
           DISPLAY "C LEN-BG=" WLEN
           MOVE FUNCTION LENGTH(CSG2) TO WLEN
           DISPLAY "C LEN-SG2=" WLEN
           MOVE FUNCTION BYTE-LENGTH(CG2) TO WLEN
           DISPLAY "C BYTES-G2=" WLEN
           GOBACK.
       END PROGRAM G2GU01.
      *>--- test
      *> id: g2-gu-cd-bit-national-subgroup
      *> rules: [2002-SR-13.16.27.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.27.2 SR2 - "All subordinate group items shall be
      *> explicitly or implicitly described as GROUP-USAGE BIT": CS, a
      *> GROUP-USAGE NATIONAL group under CG in a CD record. Accepting it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GU07.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 CG GROUP-USAGE BIT.
              10 CS GROUP-USAGE NATIONAL.
                 15 CN PIC N(2).
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: g2-gu-cd-bit-nonboolean-sub
      *> rules: [2002-SR-13.16.27.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.27.2 SR2 - every elementary item subordinate to a
      *> GROUP-USAGE BIT subject shall be usage bit, class and category
      *> boolean: CA PIC X(4) under CG in a CD record. Accepting it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GU05.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 CG GROUP-USAGE BIT.
              10 CA PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: g2-gu-cd-bit-subject-usage
      *> rules: [2002-SR-13.16.27.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.27.2 SR2 - "A USAGE clause shall not be specified for
      *> the subject of the entry": CG, in a record after a CD, writes
      *> GROUP-USAGE BIT USAGE BIT. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GU03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CREC.
           05 CG GROUP-USAGE BIT USAGE BIT.
              10 CA PIC 1(4).
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: g2-gu-ws-bit-nonboolean-sub
      *> rules: [2002-SR-13.16.27.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.27.2 SR2 - every elementary item subordinate to a
      *> GROUP-USAGE BIT subject shall be usage bit, class and category
      *> boolean: WA PIC X(4) under WG in working-storage. Accepting it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GU06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 WG GROUP-USAGE BIT.
              10 WA PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: g2-gu-ws-bit-subject-usage
      *> rules: [2002-SR-13.16.27.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.27.2 SR2 - "A USAGE clause shall not be specified for
      *> the subject of the entry": WG in working-storage writes
      *> GROUP-USAGE BIT USAGE BIT. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GU04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 WG GROUP-USAGE BIT USAGE BIT.
              10 WA PIC 1(4).
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: g2-group-usage-national-sign-separate
      *> rules: [2002-SR-13.16.27.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.27.2 SR3: "Any signed numeric data items shall be
      *> described with the SIGN IS SEPARATE clause" under GROUP-USAGE
      *> NATIONAL. N takes SIGN IS LEADING SEPARATE from its group
      *> (§2002:13.16.50.3 GR1: the clause specifies the sign "for
      *> each numeric item subordinate to the group to which it
      *> applies"); M writes its own
      *> TRAILING SEPARATE; U is unsigned. All conform, so the program
      *> compiles and runs. A separate sign is a character of its own:
      *> N is -012 (leading), M is 007+ (trailing), U is 005.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GUNSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL SIGN IS LEADING SEPARATE.
           05 H.
              10 N PIC S9(3) VALUE -12.
           05 M PIC S9(3) SIGN IS TRAILING SEPARATE VALUE 7.
           05 U PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY N " " M " " U.
           GOBACK.
       END PROGRAM G2GUNSS.
      *>--- test
      *> id: g2-gu-ws-national-signed-not-separate
      *> rules: [2002-SR-13.16.27.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.27.2 SR3 (GROUP-USAGE NATIONAL): "Any signed
      *> numeric data items shall be described with the SIGN IS
      *> SEPARATE clause." N is signed numeric under a national group
      *> with no SIGN clause at all. A prohibiting syntax rule: the
      *> program shall be refused (COBOL1653). Before kb/Work PB5711
      *> it compiled clean at 2002 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GUNSN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
           10 N PIC S9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
