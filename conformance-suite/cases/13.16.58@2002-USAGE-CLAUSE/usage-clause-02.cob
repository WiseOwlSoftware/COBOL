      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-cd-condvar-program-pointer
      *> rules: [2002-SR-13.16.58.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR10 - "An elementary data item of class index,
      *> object, or pointer shall not be a conditional variable."
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CQ, the only record of the CD, is a program-pointer (class
      *> pointer); its level-88 entry is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR08.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CQ USAGE PROGRAM-POINTER.
           88 CQ-X VALUE 1.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-condvar-program-pointer
      *> rules: [2002-SR-13.16.58.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR10 - "An elementary data item of class index,
      *> object, or pointer shall not be a conditional variable."
      *> A program-pointer is of class pointer, so the level-88 entry
      *> under PP makes it a conditional variable: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
           88 PP-X VALUE 1.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-usage-national-inherited-pic-x
      *> rules: [2002-SR-13.16.58.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR11 - an item with USAGE NATIONAL, written or
      *> inherited from a group, "shall be declared with a picture
      *> character-string that describes a boolean, national,
      *> national-edited, numeric, or numeric-edited data item".
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CC inherits NATIONAL from group CG and has PICTURE X(2), an
      *> alphanumeric item: refused; C9 PIC 9(2) is the numeric control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR12.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CG USAGE NATIONAL.
              10 C9 PIC 9(2).
              10 CC PIC X(2).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-usage-national-pic-x
      *> rules: [2002-SR-13.16.58.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR11 - an item with USAGE NATIONAL, written or
      *> inherited from a group, "shall be declared with a picture
      *> character-string that describes a boolean, national,
      *> national-edited, numeric, or numeric-edited data item".
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CX writes USAGE NATIONAL with PICTURE X(3), an alphanumeric
      *> item: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR11.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CX PIC X(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-usage-national-inherited-pic-xbx
      *> rules: [2002-SR-13.16.58.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR11 - an item with USAGE NATIONAL, written or
      *> inherited from a group, "shall be declared with a picture
      *> character-string that describes a boolean, national,
      *> national-edited, numeric, or numeric-edited data item".
      *> WD inherits NATIONAL from group WG; PICTURE XBX describes an
      *> alphanumeric-edited item, none of the five: refused. WN PIC N(2)
      *> is the national control and is not diagnosed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WG USAGE NATIONAL.
           05 WN PIC N(2).
           05 WD PIC XBX.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-usage-national-pic-a
      *> rules: [2002-SR-13.16.58.2-11]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR11 - an item with USAGE NATIONAL, written or
      *> inherited from a group, "shall be declared with a picture
      *> character-string that describes a boolean, national,
      *> national-edited, numeric, or numeric-edited data item".
      *> WA writes USAGE NATIONAL with PICTURE A(3), an alphabetic item,
      *> which is none of the five: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WA PIC A(3) USAGE NATIONAL.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002_usage_national_picture_categories
      *> rules: [2002-SR-13.16.58.2-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR11 - an elementary item whose description
      *> contains, or that is subordinate to a group whose description
      *> contains, USAGE NATIONAL "shall be declared with a picture
      *> character-string that describes a boolean, national,
      *> national-edited, numeric, or numeric-edited data item". This
      *> program writes all five categories with USAGE NATIONAL written
      *> on the item and, under groups WG and CG, inherited from the
      *> group - in working storage and in the record of an output CD,
      *> whose record description entries are ordinary data description
      *> entries (§2002:A.1.2.2 SR9: they implicitly redefine the CD's
      *> record area; CR is its only, so first, record and may carry
      *> VALUE clauses). The refused categories (alphabetic,
      *> alphanumeric, alphanumeric-edited) are the g2002-usage-national-
      *> and g2002-cd-usage-national- refusal cases beside this one.
      *> Expected values:
      *>  B: PIC 1(4) VALUE B"1010" shows 1010; its LENGTH is 4 boolean
      *>     positions (§2002:15.39.3 RV1).
      *>  N: PIC N(3) VALUE N"ABC" shows ABC, LENGTH 3 national
      *>     character positions (§2002:15.39.3 RV2).
      *>  E: PIC N(2)BN receives N"PQR": the B is an insertion space, so
      *>     PQ R, LENGTH 4.
      *>  9: PIC 9(3) VALUE 123 shows 123, LENGTH 3 (RV2).
      *>  Z: PIC ZZ9 receives 7: two suppressed zeros, so "  7".
      *>  G: inherited - GA PIC 9(2) VALUE 45, GN PIC N(2) VALUE N"XY",
      *>     GB PIC 1(2) VALUE B"01", GZ PIC Z9 receives 6 (" 6").
      *> The program fails if any of the five categories, written or
      *> inherited, is refused or loses its value in either section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UA01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L   PIC 99.
       01  WB  PIC 1(4) USAGE NATIONAL VALUE B"1010".
       01  WN  PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01  WE  PIC N(2)BN USAGE NATIONAL.
       01  W9  PIC 9(3) USAGE NATIONAL VALUE 123.
       01  WZ  PIC ZZ9 USAGE NATIONAL.
       01  WG  USAGE NATIONAL.
           05 WGA PIC 9(2) VALUE 45.
           05 WGN PIC N(2) VALUE N"XY".
           05 WGB PIC 1(2) VALUE B"01".
           05 WGZ PIC Z9.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CB  PIC 1(4) USAGE NATIONAL VALUE B"1010".
           05 CN  PIC N(3) USAGE NATIONAL VALUE N"ABC".
           05 CE  PIC N(2)BN USAGE NATIONAL.
           05 C9  PIC 9(3) USAGE NATIONAL VALUE 123.
           05 CZ  PIC ZZ9 USAGE NATIONAL.
           05 CG  USAGE NATIONAL.
              10 CGA PIC 9(2) VALUE 45.
              10 CGN PIC N(2) VALUE N"XY".
              10 CGB PIC 1(2) VALUE B"01".
              10 CGZ PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"PQR" TO WE
           MOVE 7 TO WZ
           MOVE 6 TO WGZ
           MOVE FUNCTION LENGTH(WB) TO L
           DISPLAY "WS B " WB " " L
           MOVE FUNCTION LENGTH(WN) TO L
           DISPLAY "WS N " WN " " L
           MOVE FUNCTION LENGTH(WE) TO L
           DISPLAY "WS E " WE " " L
           MOVE FUNCTION LENGTH(W9) TO L
           DISPLAY "WS 9 " W9 " " L
           DISPLAY "WS Z " WZ
           DISPLAY "WS G " WGA " " WGN " " WGB " " WGZ
           MOVE N"PQR" TO CE
           MOVE 7 TO CZ
           MOVE 6 TO CGZ
           MOVE FUNCTION LENGTH(CB) TO L
           DISPLAY "CD B " CB " " L
           MOVE FUNCTION LENGTH(CN) TO L
           DISPLAY "CD N " CN " " L
           MOVE FUNCTION LENGTH(CE) TO L
           DISPLAY "CD E " CE " " L
           MOVE FUNCTION LENGTH(C9) TO L
           DISPLAY "CD 9 " C9 " " L
           DISPLAY "CD Z " CZ
           DISPLAY "CD G " CGA " " CGN " " CGB " " CGZ
           GOBACK.
       END PROGRAM G2UA01.
      *>--- test
      *> id: g2002_cd_record_usage_representation
      *> rules: [2002-SR-13.16.58.2-12, 2002-GR-13.16.58.3-2, 2002-GR-13.16.58.3-4, 2002-GR-13.16.58.3-6, 2002-GR-13.16.58.3-7, 2002-GR-13.16.58.3-8, 2002-GR-13.16.58.3-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> At 2002 the record description entries after a CD entry are
      *> ordinary data description entries (§2002:A.1.1.2), so the USAGE
      *> clause governs them as it governs working storage. Record R
      *> below sits under an OUTPUT CD; RAW is a second record under the
      *> same CD and so implicitly redefines the same area (§2002:A.1.2.2
      *> SR9), which lets the program show the bytes each usage stores.
      *> Each image byte is shown as FUNCTION ORD - 1 (§2002:15.57: the
      *> ordinal position in the program collating sequence, lowest 1;
      *> no PROGRAM COLLATING SEQUENCE is named, so it is the native
      *> byte order).
      *>
      *> §2002:13.16.58.3 GR4 - B PIC S9(4) BINARY: radix 2; the
      *>   implementor's representation (DOC-A.1-205) is two's complement,
      *>   most significant byte first, 2 bytes for 3-4 digits, so -1234
      *>   (65536-1234 = 64302 = X"FB2E") is 251 046.
      *> §2002:13.16.58.3 GR6 - C PIC S9(4) COMP: format specified by the
      *>   implementor, identical to BINARY (DOC-A.1-208): 251 046.
      *> §2002:13.16.58.2 SR12b and GR7 - D PIC X(3), Z PIC 9(3): no
      *>   USAGE anywhere above them, so DISPLAY is implied; one byte
      *>   per character (DOC-A.1-209): lengths 3, and the area holds the
      *>   characters XYZ and 123 themselves.
      *> §2002:13.16.58.2 SR12a and GR8 - N PIC N(2): no USAGE, the
      *>   picture has 'N', so NATIONAL is implied; a national character
      *>   is a multiple of the alphanumeric size, 2 bytes UTF-16BE in
      *>   this implementation (DOC-A.1-213): length 4, N"QR" is
      *>   000 081 000 082. An implied DISPLAY would give length 2.
      *> §2002:13.16.58.3 GR9 - IX USAGE INDEX holds the occurrence
      *>   number: SET IX TO X1 (4), SET X1 TO 1, SET X1 TO IX selects
      *>   TE(4) = "D"; DOC-A.1-211 images it as an 8-byte big-endian
      *>   integer, so its last byte is 004.
      *> §2002:13.16.58.3 GR2 - the usage changes only representation,
      *>   not use: B + C + PD computes -1234 - 1234 - 12345 = -14813,
      *>   and B = C compares the two numeric values (equal).
      *> Each leg fails if the item takes another usage, width, byte
      *> order or value in the CD record area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USG01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 TE PIC X OCCURS 5 INDEXED BY X1.
       01  K   PIC S9(5) SIGN IS LEADING SEPARATE.
       01  L   PIC 99.
       01  O1  PIC 999.
       01  O2  PIC 999.
       01  O3  PIC 999.
       01  O4  PIC 999.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  R.
           05 B   PIC S9(4) BINARY.
           05 C   PIC S9(4) COMP.
           05 PD  PIC S9(5) PACKED-DECIMAL.
           05 D   PIC X(3).
           05 N   PIC N(2).
           05 Z   PIC 9(3).
           05 IX  USAGE INDEX.
       01  RAW PIC X(25).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCDE" TO T
           MOVE -1234 TO B
           MOVE -1234 TO C
           MOVE -12345 TO PD
           MOVE "XYZ" TO D
           MOVE N"QR" TO N
           MOVE 123 TO Z
           SET X1 TO 4
           SET IX TO X1
           SET X1 TO 1
           SET X1 TO IX
           MOVE FUNCTION BYTE-LENGTH(B) TO L
           COMPUTE O1 = FUNCTION ORD(RAW(1:1)) - 1
           COMPUTE O2 = FUNCTION ORD(RAW(2:1)) - 1
           DISPLAY "B LEN=" L " IMG=" O1 " " O2
           MOVE FUNCTION BYTE-LENGTH(C) TO L
           COMPUTE O1 = FUNCTION ORD(RAW(3:1)) - 1
           COMPUTE O2 = FUNCTION ORD(RAW(4:1)) - 1
           DISPLAY "C LEN=" L " IMG=" O1 " " O2
           MOVE FUNCTION BYTE-LENGTH(D) TO L
           DISPLAY "D LEN=" L " RAW=" RAW(8:3)
           MOVE FUNCTION BYTE-LENGTH(N) TO L
           COMPUTE O1 = FUNCTION ORD(RAW(11:1)) - 1
           COMPUTE O2 = FUNCTION ORD(RAW(12:1)) - 1
           COMPUTE O3 = FUNCTION ORD(RAW(13:1)) - 1
           COMPUTE O4 = FUNCTION ORD(RAW(14:1)) - 1
           DISPLAY "N LEN=" L " IMG=" O1 " " O2 " " O3 " " O4
           MOVE FUNCTION BYTE-LENGTH(Z) TO L
           DISPLAY "Z LEN=" L " RAW=" RAW(15:3)
           MOVE FUNCTION BYTE-LENGTH(IX) TO L
           COMPUTE O1 = FUNCTION ORD(RAW(25:1)) - 1
           DISPLAY "IX LEN=" L " LAST=" O1 " TE=" TE(X1)
           COMPUTE K = B + C + PD
           DISPLAY "USE SUM=" K
           IF B = C
               DISPLAY "USE B=C"
           ELSE
               DISPLAY "USE B<>C"
           END-IF
           GOBACK.
       END PROGRAM G2USG01.
      *>--- test
      *> id: g2002-cd-object-reference-in-group
      *> rules: [2002-SR-13.16.58.2-13]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR13 - the OBJECT REFERENCE, POINTER or
      *> PROGRAM-POINTER phrase "may be specified only for an elementary
      *> data item with level 1 or subordinate to a type declaration that
      *> includes the STRONG phrase".
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CJ is at level 05 under the ordinary group CR: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR15.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CN PIC X(4).
           05 CJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-pointer-in-group
      *> rules: [2002-SR-13.16.58.2-13]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR13 - the OBJECT REFERENCE, POINTER or
      *> PROGRAM-POINTER phrase "may be specified only for an elementary
      *> data item with level 1 or subordinate to a type declaration that
      *> includes the STRONG phrase".
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CP is at level 05 under the ordinary group CR, which is no
      *> type declaration: refused. The STRONG branch cannot be written
      *> under a CD: a CD record implicitly redefines the record area
      *> (A.1.2.2 SR9) and an item of a STRONG type shall not be
      *> implicitly redefined (§2002:13.16.55.2 SR4). The level-1 form
      *> is accepted by g2002_cd_record_pointer_level_1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR13.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CN PIC X(4).
           05 CP USAGE POINTER.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-program-pointer-in-group
      *> rules: [2002-SR-13.16.58.2-13]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR13 - the OBJECT REFERENCE, POINTER or
      *> PROGRAM-POINTER phrase "may be specified only for an elementary
      *> data item with level 1 or subordinate to a type declaration that
      *> includes the STRONG phrase".
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CQ is at level 05 under the ordinary group CR: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR14.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CN PIC X(4).
           05 CQ USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002_cd_record_pointer_level_1
      *> rules: [2002-SR-13.16.58.2-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR13 - "A USAGE clause with the OBJECT
      *> REFERENCE, POINTER, or PROGRAM-POINTER phrase may be specified
      *> only for an elementary data item with level 1 or subordinate to
      *> a type declaration that includes the STRONG phrase." Both
      *> permitted positions are written and used here:
      *>  - level 1: CP, CQ and CJ are level-01 records of an output CD
      *>    (§2002:A.1.2.2 SR9: ordinary record description entries
      *>    that implicitly redefine the CD's record area); WS-level 1
      *>    is the same position in working storage.
      *>  - under a STRONG type declaration: SP, level 05 under ST
      *>    TYPEDEF STRONG, reached through SV TYPE ST in working
      *>    storage. The STRONG branch cannot be written under a CD: an
      *>    item of a STRONG type "shall not be implicitly or explicitly
      *>    redefined in whole or in part" (§2002:13.16.55.2 SR4) and a
      *>    CD record implicitly redefines the record area.
      *> The CD records share one area, so each is set and used before
      *> the next is set. Expected lines: CP and SP each address BUF,
      *> so BX shows WXYZ twice; CQ is set to the entry G2UA02S, whose
      *> CALL shows SUB CALLED; CJ, set to NULL, compares equal to NULL.
      *> The refused positions are the g2002-cd-*-in-group cases.
      *> The program fails if any permitted entry is refused or does not
      *> hold the value set into it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UA02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF PIC X(4) VALUE "WXYZ".
       01  BX BASED.
           05 BXC PIC X(4).
       01  ST TYPEDEF STRONG.
           05 SP USAGE POINTER.
           05 SN PIC 9(3).
       01  SV TYPE ST.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CP USAGE POINTER.
       01  CQ USAGE PROGRAM-POINTER.
       01  CJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           SET CP TO ADDRESS OF BUF
           SET ADDRESS OF BX TO CP
           DISPLAY "CP BX=" BXC
           SET SP OF SV TO CP
           SET ADDRESS OF BX TO NULL
           SET ADDRESS OF BX TO SP OF SV
           DISPLAY "SP BX=" BXC
           SET CQ TO ENTRY "G2UA02S"
           CALL CQ
           SET CJ TO NULL
           IF CJ = NULL
               DISPLAY "CJ NULL"
           ELSE
               DISPLAY "CJ NOT NULL"
           END-IF
           GOBACK.
       END PROGRAM G2UA02.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UA02S.
       PROCEDURE DIVISION.
           DISPLAY "SUB CALLED".
           EXIT PROGRAM.
       END PROGRAM G2UA02S.
