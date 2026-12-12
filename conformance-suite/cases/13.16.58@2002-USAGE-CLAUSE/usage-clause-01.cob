      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-usage-every-2002-form
      *> rules: [2002-FMT-13.16.58.1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:13.16.58.1 general format - [USAGE IS] BINARY,
      *> BINARY-CHAR / -SHORT / -LONG / -DOUBLE [SIGNED | UNSIGNED], BIT,
      *> COMPUTATIONAL, COMP, DISPLAY, FLOAT-SHORT / -LONG / -EXTENDED,
      *> INDEX, NATIONAL, OBJECT REFERENCE [interface-name-1 | [FACTORY
      *> OF] ACTIVE-CLASS | [FACTORY OF] class-name-1 [ONLY]],
      *> PACKED-DECIMAL, POINTER [TO type-name-1], PROGRAM-POINTER [TO
      *> program-prototype-name-1]. Every form is written, with and
      *> without the optional USAGE IS, and each item is used:
      *>  - numeric usages hold their VALUE (within the BINARY-* minimum
      *>    ranges of §2002:13.16.58.3 GR11; 1.5, 2.5, 3.5 are exact in
      *>    any binary float) and compare equal to it;
      *>  - BIT holds B"1010", DISPLAY "DSP", NATIONAL N"NN";
      *>  - INDEX: an index-name's value is saved in U18 and restored, so
      *>    TE(IX) is the fourth element "D";
      *>  - object references and pointers start null ("data items of
      *>    class object and class pointer are initialized to null",
      *>    §2002:13.16.61.3 GR4);
      *>  - POINTER TO and PROGRAM-POINTER TO are written on TYPEDEF
      *>    entries, as §2002:13.16.58.2 SR17 and SR18 require; ADDRESS OF
      *>    the strongly-typed W28 is restricted to T28 (§2002:8.4.2.11.3
      *>    GR2), so it may be SET into U28 (§2002:14.8.35.2 SR19);
      *>  - a G2USGC object is created and reached through the interface
      *>    reference U21 (HELLO) and the class reference U22, whose method
      *>    MK holds ACTIVE-CLASS and FACTORY OF ACTIVE-CLASS references.
      *> The program prototype G2USGPR comes first in the compilation
      *> group (§2002:10.5.2 SR1 "function-prototypes and
      *> program-prototypes shall precede all other types of source
      *> units").
      *> DERIVATION: each IF prints its OK line; "INDEX D"; "HELLO" from
      *> the interface invocation; "ACTIVE-CLASS OK" (R1 SET TO SELF is
      *> not null, R2 untouched is null). A leg fails if any 2002 form is
      *> refused or an item does not hold or compare to its value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USGPR IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 PIC X.
       PROCEDURE DIVISION USING L1.
       END PROGRAM G2USGPR.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2USGI.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       END METHOD HELLO.
       END INTERFACE G2USGI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USG07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2USGC
           INTERFACE G2USGI
           PROGRAM G2USGPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U01 PIC S9(4) USAGE IS BINARY VALUE -7.
       01  U02 USAGE IS BINARY-CHAR VALUE -5.
       01  U03 USAGE BINARY-CHAR SIGNED VALUE -6.
       01  U04 BINARY-CHAR UNSIGNED VALUE 250.
       01  U05 USAGE IS BINARY-SHORT SIGNED VALUE -300.
       01  U06 BINARY-SHORT UNSIGNED VALUE 60000.
       01  U07 USAGE BINARY-LONG VALUE -70000.
       01  U08 BINARY-LONG UNSIGNED VALUE 4000000000.
       01  U09 USAGE IS BINARY-DOUBLE SIGNED VALUE -9.
       01  U10 BINARY-DOUBLE UNSIGNED VALUE 9.
       01  U11 PIC 1(4) USAGE IS BIT VALUE B"1010".
       01  U12 PIC S9(4) USAGE IS COMPUTATIONAL VALUE 12.
       01  U13 PIC S9(4) COMP VALUE 13.
       01  U14 PIC X(3) USAGE IS DISPLAY VALUE "DSP".
       01  U15 USAGE IS FLOAT-SHORT VALUE 1.5.
       01  U16 FLOAT-LONG VALUE 2.5.
       01  U17 USAGE FLOAT-EXTENDED VALUE 3.5.
       01  U18 USAGE IS INDEX.
       01  U19 PIC N(2) USAGE IS NATIONAL VALUE N"NN".
       01  U20 USAGE IS OBJECT REFERENCE.
       01  U21 USAGE OBJECT REFERENCE G2USGI.
       01  U22 OBJECT REFERENCE G2USGC.
       01  U23 USAGE OBJECT REFERENCE FACTORY OF G2USGC.
       01  U24 USAGE OBJECT REFERENCE G2USGC ONLY.
       01  U25 USAGE OBJECT REFERENCE FACTORY OF G2USGC ONLY.
       01  U26 PIC S9(5) USAGE IS PACKED-DECIMAL VALUE -26.
       01  U27 USAGE IS POINTER.
       01  T28 TYPEDEF STRONG.
           05  T28A PIC X(4) VALUE "W28!".
       01  W28 TYPE T28.
       01  P28 TYPEDEF USAGE POINTER TO T28.
       01  U28 TYPE P28.
       01  U29 USAGE IS PROGRAM-POINTER.
       01  P30 TYPEDEF PROGRAM-POINTER TO G2USGPR.
       01  U30 TYPE P30.
       01  TBL.
           05  TE PIC X OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
           IF U01 = -7 AND U02 = -5 AND U03 = -6 AND U04 = 250
              AND U05 = -300 AND U06 = 60000 AND U07 = -70000
              AND U08 = 4000000000 AND U09 = -9 AND U10 = 9
               DISPLAY "BINARY OK"
           ELSE
               DISPLAY "BINARY BAD"
           END-IF.
           IF U11 = B"1010" DISPLAY "BIT OK" ELSE DISPLAY "BIT BAD".
           IF U12 = 12 AND U13 = 13 AND U14 = "DSP" AND U26 = -26
               DISPLAY "COMP DISPLAY PACKED OK"
           ELSE
               DISPLAY "COMP DISPLAY PACKED BAD"
           END-IF.
           IF U15 = 1.5 AND U16 = 2.5 AND U17 = 3.5
               DISPLAY "FLOAT OK"
           ELSE
               DISPLAY "FLOAT BAD"
           END-IF.
           MOVE "ABCDE" TO TBL.
           SET IX TO 4.
           SET U18 TO IX.
           SET IX TO 1.
           SET IX TO U18.
           DISPLAY "INDEX " TE(IX).
           IF U19 = N"NN" DISPLAY "NATIONAL OK" ELSE
               DISPLAY "NATIONAL BAD".
           IF U20 = NULL AND U21 = NULL AND U22 = NULL AND U23 = NULL
              AND U24 = NULL AND U25 = NULL
               DISPLAY "OBJREFS NULL"
           ELSE
               DISPLAY "OBJREFS BAD"
           END-IF.
           IF U27 = NULL AND U28 = NULL AND U29 = NULL AND U30 = NULL
               DISPLAY "POINTERS NULL"
           ELSE
               DISPLAY "POINTERS BAD"
           END-IF.
           SET U28 TO ADDRESS OF W28.
           SET U27 TO ADDRESS OF U14.
           IF U28 = ADDRESS OF W28 AND U27 NOT = NULL
               DISPLAY "POINTER TO OK"
               ELSE DISPLAY "POINTER TO BAD".
           INVOKE G2USGC "NEW" RETURNING U22.
           SET U21 TO U22.
           SET U20 TO U22.
           INVOKE U21 "HELLO".
           INVOKE U22 "MK".
           STOP RUN.
       END PROGRAM G2USG07.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2USGC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE G2USGI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS G2USGI.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD HELLO.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  R1 USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01  R2 USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
           SET R1 TO SELF.
           IF R1 NOT = NULL AND R2 = NULL
               DISPLAY "ACTIVE-CLASS OK"
           END-IF.
       END METHOD MK.
       END OBJECT.
       END CLASS G2USGC.
      *>--- test
      *> id: g2002_group_usage_not_the_group
      *> rules: [2002-GR-13.16.58.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR1 - "If the USAGE clause is specified or
      *> implied at a group level, it applies only to each elementary
      *> item in the group and not to the group itself." A group with a
      *> USAGE clause and no GROUP-USAGE clause therefore stays an
      *> alphanumeric group, and FUNCTION LENGTH measures it in
      *> alphanumeric character positions (§2002:15.39.3 RV3), while a
      *> GROUP-USAGE group is a national group (§2002:13.16.27.3 GR2a,
      *> RV2) or a bit group (§2002:13.16.27.3 GR1a, RV1). The same
      *> groups are written in working storage and in the record of an
      *> output CD (§2002:A.1.2.2 SR9: an ordinary record description).
      *>  GP USAGE PACKED-DECIMAL over 9(3) and S9(5): each leaf is
      *>    packed, digits/2+1 bytes (DOC-A.1-215) = 2 + 3; the group is
      *>    alphanumeric: LENGTH 05 (a packed group would be no group).
      *>  GN USAGE NATIONAL over N(3): the leaf is national, 2 bytes per
      *>    character (DOC-A.1-213); GN is an alphanumeric group of 6
      *>    positions: LENGTH 06. GU GROUP-USAGE NATIONAL over the same
      *>    leaf is a national group: LENGTH 03.
      *>  GB USAGE BIT over 1(4) 1(4): the two bit leaves are adjacent
      *>    (§2002:8.5.1.5.3) and fill 8 bits; GB is an alphanumeric
      *>    group, 1 position: LENGTH 01. GG GROUP-USAGE BIT over the
      *>    same leaves is a bit group of 8 boolean positions: LENGTH 08.
      *> Each USAGE line fails if the usage is applied to the group
      *> itself (GN 03, GB 08) or not to its leaves (GP 08, GN 03).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UA04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L   PIC 99.
       01  WR.
           05 WGP USAGE PACKED-DECIMAL.
              10 WPA PIC 9(3).
              10 WPB PIC S9(5).
           05 WGN USAGE NATIONAL.
              10 WN1 PIC N(3).
           05 WGU GROUP-USAGE NATIONAL.
              10 WN2 PIC N(3).
           05 WGB USAGE BIT.
              10 WB1 PIC 1(4).
              10 WB2 PIC 1(4).
           05 WGG GROUP-USAGE BIT.
              10 WB3 PIC 1(4).
              10 WB4 PIC 1(4).
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CGP USAGE PACKED-DECIMAL.
              10 CPA PIC 9(3).
              10 CPB PIC S9(5).
           05 CGN USAGE NATIONAL.
              10 CN1 PIC N(3).
           05 CGU GROUP-USAGE NATIONAL.
              10 CN2 PIC N(3).
           05 CGB USAGE BIT.
              10 CB1 PIC 1(4).
              10 CB2 PIC 1(4).
           05 CGG GROUP-USAGE BIT.
              10 CB3 PIC 1(4).
              10 CB4 PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(WGP) TO L
           DISPLAY "WS GP " L
           MOVE FUNCTION LENGTH(WGN) TO L
           DISPLAY "WS GN " L
           MOVE FUNCTION LENGTH(WGU) TO L
           DISPLAY "WS GU " L
           MOVE FUNCTION LENGTH(WGB) TO L
           DISPLAY "WS GB " L
           MOVE FUNCTION LENGTH(WGG) TO L
           DISPLAY "WS GG " L
           MOVE FUNCTION LENGTH(CGP) TO L
           DISPLAY "CD GP " L
           MOVE FUNCTION LENGTH(CGN) TO L
           DISPLAY "CD GN " L
           MOVE FUNCTION LENGTH(CGU) TO L
           DISPLAY "CD GU " L
           MOVE FUNCTION LENGTH(CGB) TO L
           DISPLAY "CD GB " L
           MOVE FUNCTION LENGTH(CGG) TO L
           DISPLAY "CD GG " L
           GOBACK.
       END PROGRAM G2UA04.
      *>--- test
      *> id: g2002_usage_packed_decimal_storage
      *> rules: [2002-GR-13.16.58.3-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR10 - USAGE PACKED-DECIMAL uses "a radix of
      *> 10", "each digit position shall occupy the minimum possible
      *> configuration in computer storage", the implementor specifies
      *> the representation "including the representation of any
      *> algebraic sign", and "Sufficient computer storage shall be
      *> allocated by the implementor to contain the maximum range of
      *> values implied by the associated decimal picture
      *> character-string". The implementor's specification
      *> (DOC-A.1-215): binary-coded decimal, one nibble per digit,
      *> most significant first, a trailing sign nibble C (+), D (-)
      *> or F (no operational sign), digits/2+1 bytes. The items stand
      *> in working storage (group WP, shown through WRAW REDEFINES
      *> WP) and in the record of an output CD (KR, shown through KRAW,
      *> a second record that implicitly redefines the same area,
      *> §2002:A.1.2.2 SR9).
      *>  LEN: 9 -> 1, 9(2) -> 2, 9(3) -> 2, S9(4) -> 3, 9(5) -> 3,
      *>   S9(18) -> 10, S9(31) -> 16 bytes (FUNCTION BYTE-LENGTH).
      *>  MAX: each item holds the largest magnitude its picture implies
      *>   (9, 99, 999, -9999, 99999, eighteen and thirty-one 9s).
      *>  IMG: radix 10 per nibble - C = 123 is X"123F" = 018 063 and
      *>   D = -1234 is X"01234D" = 001 035 077 (bytes 4-5 and 6-8,
      *>   shown as FUNCTION ORD - 1 in the native byte order).
      *> A line fails if an item takes more or less storage than one
      *> nibble per digit plus the sign, truncates its maximum, or is
      *> held in another radix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UA06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L   PIC 99.
       01  O1  PIC 999.
       01  O2  PIC 999.
       01  O3  PIC 999.
       01  O4  PIC 999.
       01  O5  PIC 999.
       01  WP.
           05 WA PIC 9 USAGE PACKED-DECIMAL.
           05 WB PIC 9(2) USAGE PACKED-DECIMAL.
           05 WC PIC 9(3) USAGE PACKED-DECIMAL.
           05 WD PIC S9(4) USAGE PACKED-DECIMAL.
           05 WE PIC 9(5) USAGE PACKED-DECIMAL.
           05 WF PIC S9(18) USAGE PACKED-DECIMAL.
           05 WG PIC S9(31) USAGE PACKED-DECIMAL.
       01  WRAW REDEFINES WP PIC X(37).
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  KR.
           05 KA PIC 9 USAGE PACKED-DECIMAL.
           05 KB PIC 9(2) USAGE PACKED-DECIMAL.
           05 KC PIC 9(3) USAGE PACKED-DECIMAL.
           05 KD PIC S9(4) USAGE PACKED-DECIMAL.
           05 KE PIC 9(5) USAGE PACKED-DECIMAL.
           05 KF PIC S9(18) USAGE PACKED-DECIMAL.
           05 KG PIC S9(31) USAGE PACKED-DECIMAL.
       01  KRAW PIC X(37).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 9 TO WA
           MOVE FUNCTION BYTE-LENGTH(WA) TO L
           IF WA = 9
               DISPLAY "WS A LEN=" L " MAX OK"
           ELSE
               DISPLAY "WS A LEN=" L " MAX BAD"
           END-IF
           MOVE 99 TO WB
           MOVE FUNCTION BYTE-LENGTH(WB) TO L
           IF WB = 99
               DISPLAY "WS B LEN=" L " MAX OK"
           ELSE
               DISPLAY "WS B LEN=" L " MAX BAD"
           END-IF
           MOVE 999 TO WC
           MOVE FUNCTION BYTE-LENGTH(WC) TO L
           IF WC = 999
               DISPLAY "WS C LEN=" L " MAX OK"
           ELSE
               DISPLAY "WS C LEN=" L " MAX BAD"
           END-IF
           MOVE -9999 TO WD
           MOVE FUNCTION BYTE-LENGTH(WD) TO L
           IF WD = -9999
               DISPLAY "WS D LEN=" L " MAX OK"
           ELSE
               DISPLAY "WS D LEN=" L " MAX BAD"
           END-IF
           MOVE 99999 TO WE
           MOVE FUNCTION BYTE-LENGTH(WE) TO L
           IF WE = 99999
               DISPLAY "WS E LEN=" L " MAX OK"
           ELSE
               DISPLAY "WS E LEN=" L " MAX BAD"
           END-IF
           MOVE -999999999999999999 TO WF
           MOVE FUNCTION BYTE-LENGTH(WF) TO L
           IF WF = -999999999999999999
               DISPLAY "WS F LEN=" L " MAX OK"
           ELSE
               DISPLAY "WS F LEN=" L " MAX BAD"
           END-IF
           MOVE -9999999999999999999999999999999 TO WG
           MOVE FUNCTION BYTE-LENGTH(WG) TO L
           IF WG = -9999999999999999999999999999999
               DISPLAY "WS G LEN=" L " MAX OK"
           ELSE
               DISPLAY "WS G LEN=" L " MAX BAD"
           END-IF
           MOVE 123 TO WC
           MOVE -1234 TO WD
           COMPUTE O1 = FUNCTION ORD(WRAW(4:1)) - 1
           COMPUTE O2 = FUNCTION ORD(WRAW(5:1)) - 1
           COMPUTE O3 = FUNCTION ORD(WRAW(6:1)) - 1
           COMPUTE O4 = FUNCTION ORD(WRAW(7:1)) - 1
           COMPUTE O5 = FUNCTION ORD(WRAW(8:1)) - 1
           DISPLAY "WS IMG C=" O1 " " O2 " D=" O3 " " O4 " " O5
           MOVE 9 TO KA
           MOVE FUNCTION BYTE-LENGTH(KA) TO L
           IF KA = 9
               DISPLAY "CD A LEN=" L " MAX OK"
           ELSE
               DISPLAY "CD A LEN=" L " MAX BAD"
           END-IF
           MOVE 99 TO KB
           MOVE FUNCTION BYTE-LENGTH(KB) TO L
           IF KB = 99
               DISPLAY "CD B LEN=" L " MAX OK"
           ELSE
               DISPLAY "CD B LEN=" L " MAX BAD"
           END-IF
           MOVE 999 TO KC
           MOVE FUNCTION BYTE-LENGTH(KC) TO L
           IF KC = 999
               DISPLAY "CD C LEN=" L " MAX OK"
           ELSE
               DISPLAY "CD C LEN=" L " MAX BAD"
           END-IF
           MOVE -9999 TO KD
           MOVE FUNCTION BYTE-LENGTH(KD) TO L
           IF KD = -9999
               DISPLAY "CD D LEN=" L " MAX OK"
           ELSE
               DISPLAY "CD D LEN=" L " MAX BAD"
           END-IF
           MOVE 99999 TO KE
           MOVE FUNCTION BYTE-LENGTH(KE) TO L
           IF KE = 99999
               DISPLAY "CD E LEN=" L " MAX OK"
           ELSE
               DISPLAY "CD E LEN=" L " MAX BAD"
           END-IF
           MOVE -999999999999999999 TO KF
           MOVE FUNCTION BYTE-LENGTH(KF) TO L
           IF KF = -999999999999999999
               DISPLAY "CD F LEN=" L " MAX OK"
           ELSE
               DISPLAY "CD F LEN=" L " MAX BAD"
           END-IF
           MOVE -9999999999999999999999999999999 TO KG
           MOVE FUNCTION BYTE-LENGTH(KG) TO L
           IF KG = -9999999999999999999999999999999
               DISPLAY "CD G LEN=" L " MAX OK"
           ELSE
               DISPLAY "CD G LEN=" L " MAX BAD"
           END-IF
           MOVE 123 TO KC
           MOVE -1234 TO KD
           COMPUTE O1 = FUNCTION ORD(KRAW(4:1)) - 1
           COMPUTE O2 = FUNCTION ORD(KRAW(5:1)) - 1
           COMPUTE O3 = FUNCTION ORD(KRAW(6:1)) - 1
           COMPUTE O4 = FUNCTION ORD(KRAW(7:1)) - 1
           COMPUTE O5 = FUNCTION ORD(KRAW(8:1)) - 1
           DISPLAY "CD IMG C=" O1 " " O2 " D=" O3 " " O4 " " O5
           GOBACK.
       END PROGRAM G2UA06.
      *>--- test
      *> id: g2002_cd_record_binary_ranges
      *> rules: [2002-GR-13.16.58.3-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR11 - "Any integer value of n within the
      *> specified range shall be expressible in the given usage", with
      *> the minimum ranges of its table, and for signed items "any
      *> number that may be expressed as BINARY-CHAR shall also be
      *> expressible as BINARY-SHORT", and so on up to BINARY-DOUBLE.
      *> The items are the record of an output CD, an ordinary record
      *> description (§2002:A.1.2.2 SR9); working storage is shown at
      *> 2002 by cases/13.18.60-USAGE/binary_usage.
      *> The table prints a strict "<" on each signed lower bound, so
      *> the signed lower end of a minimum range is -2**(w-1)+1.
      *> Each line stores both ends of one minimum range and compares
      *> each item with the literal it received: OK when both hold.
      *>  CS -127 / 127            CU 0 / 255
      *>  SS -32767 / 32767        SU 0 / 65535
      *>  LS -2147483647 / 2147483647
      *>  LU 0 / 4294967295
      *>  DS -9223372036854775807 / 9223372036854775807
      *>  DU 0 / 18446744073709551615
      *> NEST: -127 and 127 held in BINARY-CHAR SIGNED, moved to SHORT,
      *> then LONG, then DOUBLE, are still -127 and 127.
      *> A line fails if an item cannot hold an end of its range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UA07.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 CS1 USAGE BINARY-CHAR SIGNED.
           05 CS2 USAGE BINARY-CHAR SIGNED.
           05 CU1 USAGE BINARY-CHAR UNSIGNED.
           05 CU2 USAGE BINARY-CHAR UNSIGNED.
           05 SS1 USAGE BINARY-SHORT SIGNED.
           05 SS2 USAGE BINARY-SHORT SIGNED.
           05 SU1 USAGE BINARY-SHORT UNSIGNED.
           05 SU2 USAGE BINARY-SHORT UNSIGNED.
           05 LS1 USAGE BINARY-LONG SIGNED.
           05 LS2 USAGE BINARY-LONG SIGNED.
           05 LU1 USAGE BINARY-LONG UNSIGNED.
           05 LU2 USAGE BINARY-LONG UNSIGNED.
           05 DS1 USAGE BINARY-DOUBLE SIGNED.
           05 DS2 USAGE BINARY-DOUBLE SIGNED.
           05 DU1 USAGE BINARY-DOUBLE UNSIGNED.
           05 DU2 USAGE BINARY-DOUBLE UNSIGNED.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -127 TO CS1
           MOVE 127 TO CS2
           IF CS1 = -127 AND CS2 = 127
               DISPLAY "CS OK" ELSE DISPLAY "CS BAD" END-IF
           MOVE 0 TO CU1
           MOVE 255 TO CU2
           IF CU1 = 0 AND CU2 = 255
               DISPLAY "CU OK" ELSE DISPLAY "CU BAD" END-IF
           MOVE -32767 TO SS1
           MOVE 32767 TO SS2
           IF SS1 = -32767 AND SS2 = 32767
               DISPLAY "SS OK" ELSE DISPLAY "SS BAD" END-IF
           MOVE 0 TO SU1
           MOVE 65535 TO SU2
           IF SU1 = 0 AND SU2 = 65535
               DISPLAY "SU OK" ELSE DISPLAY "SU BAD" END-IF
           MOVE -2147483647 TO LS1
           MOVE 2147483647 TO LS2
           IF LS1 = -2147483647 AND LS2 = 2147483647
               DISPLAY "LS OK" ELSE DISPLAY "LS BAD" END-IF
           MOVE 0 TO LU1
           MOVE 4294967295 TO LU2
           IF LU1 = 0 AND LU2 = 4294967295
               DISPLAY "LU OK" ELSE DISPLAY "LU BAD" END-IF
           MOVE -9223372036854775807 TO DS1
           MOVE 9223372036854775807 TO DS2
           IF DS1 = -9223372036854775807
              AND DS2 = 9223372036854775807
               DISPLAY "DS OK" ELSE DISPLAY "DS BAD" END-IF
           MOVE 0 TO DU1
           MOVE 18446744073709551615 TO DU2
           IF DU1 = 0 AND DU2 = 18446744073709551615
               DISPLAY "DU OK" ELSE DISPLAY "DU BAD" END-IF
           MOVE CS1 TO SS1
           MOVE CS2 TO SS2
           MOVE SS1 TO LS1
           MOVE SS2 TO LS2
           MOVE LS1 TO DS1
           MOVE LS2 TO DS2
           IF DS1 = -127 AND DS2 = 127
               DISPLAY "NEST OK" ELSE DISPLAY "NEST BAD" END-IF
           GOBACK.
       END PROGRAM G2UA07.
      *>--- test
      *> id: g2002_cd_record_fixed_width_usages
      *> rules: [2002-GR-13.16.58.3-12, 2002-GR-13.16.58.3-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> At 2002 the record description entries after a CD entry are
      *> ordinary data description entries (§2002:A.1.1.2), and an
      *> output CD's records carry no class or size restriction
      *> (§2002:A.1.2.2 SR9), so the float and BINARY-xxx usages are
      *> defined there by the same rules as in working storage.
      *> §2002:13.16.58.3 GR12 - float-short, float-long and
      *>   float-extended are SIGNED numeric items: FS holds -1.5, and
      *>   FL = FS * 2 = -3, FE = FL * 2 = -6 (line FLOAT-SIGNED OK).
      *>   A value held in float-short is expressible in float-long,
      *>   and one held in float-long in float-extended: 0.1 is not
      *>   exact in binary floating point, so FS keeps the nearest
      *>   float-short value; moved to FL and then to FE it compares
      *>   equal to FS (line FLOAT-NEST OK). The size is the
      *>   implementor's: binary32 / binary64 / binary64 (DOC-A.1-207),
      *>   lengths 4 8 8.
      *> §2002:13.16.58.3 GR13 - the length of a SIGNED item equals
      *>   that of the UNSIGNED item of the same usage; DOC-A.1-207
      *>   gives 1 2 4 8. The alignment is the same too: no alignment
      *>   filler is inserted (DOC-A.1-205: alignment none), so the
      *>   record is 4+8+8+1+1+2+2+4+4+8+8 = 50 bytes.
      *> Each leg fails if a CD record item of these usages is
      *> unsigned, loses precision on widening, or takes another width.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2USG02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L1  PIC 99.
       01  L2  PIC 99.
       01  L3  PIC 99.
       01  L4  PIC 99.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CREC.
           05  FS USAGE FLOAT-SHORT.
           05  FL USAGE FLOAT-LONG.
           05  FE USAGE FLOAT-EXTENDED.
           05  BCS USAGE BINARY-CHAR SIGNED.
           05  BCU USAGE BINARY-CHAR UNSIGNED.
           05  BSS USAGE BINARY-SHORT SIGNED.
           05  BSU USAGE BINARY-SHORT UNSIGNED.
           05  BLS USAGE BINARY-LONG SIGNED.
           05  BLU USAGE BINARY-LONG UNSIGNED.
           05  BDS USAGE BINARY-DOUBLE SIGNED.
           05  BDU USAGE BINARY-DOUBLE UNSIGNED.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -1.5 TO FS
           COMPUTE FL = FS * 2
           COMPUTE FE = FL * 2
           IF FS < 0 AND FL = -3 AND FE = -6
               DISPLAY "FLOAT-SIGNED OK"
           ELSE
               DISPLAY "FLOAT-SIGNED BAD"
           END-IF
           MOVE 0.1 TO FS
           MOVE FS TO FL
           MOVE FL TO FE
           IF FL = FS AND FE = FS
               DISPLAY "FLOAT-NEST OK"
           ELSE
               DISPLAY "FLOAT-NEST BAD"
           END-IF
           MOVE FUNCTION BYTE-LENGTH(FS) TO L1
           MOVE FUNCTION BYTE-LENGTH(FL) TO L2
           MOVE FUNCTION BYTE-LENGTH(FE) TO L3
           DISPLAY "FLOAT LEN " L1 " " L2 " " L3
           MOVE FUNCTION BYTE-LENGTH(BCS) TO L1
           MOVE FUNCTION BYTE-LENGTH(BCU) TO L2
           DISPLAY "CHAR LEN " L1 " " L2
           MOVE FUNCTION BYTE-LENGTH(BSS) TO L1
           MOVE FUNCTION BYTE-LENGTH(BSU) TO L2
           DISPLAY "SHORT LEN " L1 " " L2
           MOVE FUNCTION BYTE-LENGTH(BLS) TO L1
           MOVE FUNCTION BYTE-LENGTH(BLU) TO L2
           DISPLAY "LONG LEN " L1 " " L2
           MOVE FUNCTION BYTE-LENGTH(BDS) TO L1
           MOVE FUNCTION BYTE-LENGTH(BDU) TO L2
           DISPLAY "DOUBLE LEN " L1 " " L2
           MOVE FUNCTION BYTE-LENGTH(CREC) TO L1
           DISPLAY "RECORD LEN " L1
           GOBACK.
       END PROGRAM G2USG02.
      *>--- test
      *> id: g2002_cd_record_object_reference_kinds
      *> rules: [2002-GR-13.16.58.3-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR14 - an object reference "shall contain
      *> either null or a reference to an object", within the limits of
      *> its descriptor. Each kind the 2002 format allows outside a
      *> method is declared as a level-1 record of an output CD
      *> (§2002:13.16.58.2 SR13 permits level 1; ACTIVE-CLASS is refused
      *> there by g2002-cd-record-active-class, SR15). The records
      *> implicitly redefine one area (§2002:A.1.2.2 SR9), so each is
      *> set and used before the next is set, and no SET has a sender
      *> sharing that area.
      *> INVOKE resolves on the object held (§2002:14.8.22.3 GR2), so
      *> each line names the class of the object the reference holds:
      *>  1 GR14d 2.b (ONLY, no FACTORY): INVOKE G2UAB "NEW" returns a
      *>    reference to a new instance of G2UAB (§2002:16.1.1.1 GR1)
      *>    into CBO; WHO prints  BASE.
      *>  2 GR14d 1.b (no ONLY, no FACTORY): D holds a G2UAD instance,
      *>    a subclass; SET CB TO D places that reference in CB
      *>    (§2002:14.8.35.3 GR8); WHO prints  DERIVED.
      *>  3 GR14d 1.a (FACTORY, no ONLY): SET CFX TO G2UAD places the
      *>    factory object of the subclass in CFX (§2002:14.8.35.3 GR9);
      *>    TAG prints  FTAG-D.
      *>  4 GR14d 2.a (FACTORY ONLY): SET CFO TO G2UAB, the factory of
      *>    exactly the class; TAG prints  FTAG-B.
      *>  5 GR14c (interface-name-1): SET CI TO D; a G2UAD instance
      *>    implements G2UAI; PING prints  IPING-D.
      *>  6 GR14b (universal): CU holds the factory object of G2UAB
      *>    (TAG prints FTAG-B) and then the G2UAD instance (WHO prints
      *>    DERIVED) - "Its content may be a reference to any object".
      *>  7 GR14 null: SET CU TO NULL; CU = NULL is true, CU NULL.
      *> A line fails if a CD object reference does not keep the
      *> reference placed in it or dispatches on the declared class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UA03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE G2UAI
           CLASS G2UAB
           CLASS G2UAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D   USAGE OBJECT REFERENCE G2UAD.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CBO USAGE OBJECT REFERENCE G2UAB ONLY.
       01  CB  USAGE OBJECT REFERENCE G2UAB.
       01  CFX  USAGE OBJECT REFERENCE FACTORY OF G2UAB.
       01  CFO USAGE OBJECT REFERENCE FACTORY OF G2UAB ONLY.
       01  CI  USAGE OBJECT REFERENCE G2UAI.
       01  CU  USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2UAB "NEW" RETURNING CBO
           INVOKE CBO "WHO"
           INVOKE G2UAD "NEW" RETURNING D
           SET CB TO D
           INVOKE CB "WHO"
           SET CFX TO G2UAD
           INVOKE CFX "TAG"
           SET CFO TO G2UAB
           INVOKE CFO "TAG"
           SET CI TO D
           INVOKE CI "PING"
           SET CU TO G2UAB
           INVOKE CU "TAG"
           SET CU TO D
           INVOKE CU "WHO"
           SET CU TO NULL
           IF CU = NULL
               DISPLAY "CU NULL"
           ELSE
               DISPLAY "CU NOT NULL"
           END-IF
           GOBACK.
       END PROGRAM G2UA03.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2UAI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE G2UAI.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2UAB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE G2UAI.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-B".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS G2UAI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING-B".
       END METHOD PING.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BASE".
       END METHOD WHO.
       END OBJECT.
       END CLASS G2UAB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2UAD INHERITS FROM G2UAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE G2UAI
           CLASS G2UAB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-D".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS G2UAI.
       PROCEDURE DIVISION.
       METHOD-ID. PING OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING-D".
       END METHOD PING.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DERIVED".
       END METHOD WHO.
       END OBJECT.
       END CLASS G2UAD.
      *>--- test
      *> id: g2002_cd_record_bit_alignment
      *> rules: [2002-GR-13.16.58.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR5 - "The USAGE BIT clause specifies that
      *> bits shall be used to represent a boolean data item. A data item
      *> described with USAGE BIT is a bit data item. The alignment of a
      *> data item described with USAGE BIT is specified in 8.5.1.5.3".
      *> CR is the record of an output CD (§2002:A.1.2.2 SR9: an
      *> ordinary record description); RAW, a second record of the same
      *> CD, implicitly redefines the same area and shows its bytes as
      *> FUNCTION ORD - 1 (native byte order, no PROGRAM COLLATING
      *> SEQUENCE).
      *> §2002:8.5.1.5.3 - an elementary bit item "immediately following
      *> an elementary bit data item ... of the same level" is aligned
      *> "at the next bit position": B2 follows B1 in the same byte, B3
      *> starts the next byte after them. X1 is not a bit item, so
      *> implicit filler bits follow B3 "as needed to advance alignment
      *> to a required natural boundary for the next item" - a byte.
      *> Bits are packed high-order bit first (D-USAGE-BIT).
      *>  RAW is first set to LOW-VALUES, then B1 = B"1010",
      *>  B2 = B"0101", B3 = B"111", X1 = "Z":
      *>   byte 1 = 1010 0101 = 165; byte 2 = 111 and five filler bits
      *>   still zero = 1110 0000 = 224; byte 3 = "Z" = 090.
      *>  LENGTH(CR) is 3 alphanumeric positions (§2002:15.39.3 RV3);
      *>  LENGTH(B1) is 4 boolean positions (RV1): B1 is a bit data item.
      *> The program fails if a bit item takes a character position per
      *> bit (LENGTH 12), if B2 starts a new byte, or if no filler
      *> precedes X1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UA05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L   PIC 99.
       01  O1  PIC 999.
       01  O2  PIC 999.
       01  O3  PIC 999.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CR.
           05 B1 PIC 1(4) USAGE BIT.
           05 B2 PIC 1(4) USAGE BIT.
           05 B3 PIC 1(3) USAGE BIT.
           05 X1 PIC X.
       01  RAW PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE LOW-VALUES TO RAW
           MOVE B"1010" TO B1
           MOVE B"0101" TO B2
           MOVE B"111" TO B3
           MOVE "Z" TO X1
           DISPLAY "BITS " B1 " " B2 " " B3 " " X1
           MOVE FUNCTION LENGTH(CR) TO L
           DISPLAY "CR LEN " L
           MOVE FUNCTION LENGTH(B1) TO L
           DISPLAY "B1 LEN " L
           COMPUTE O1 = FUNCTION ORD(RAW(1:1)) - 1
           COMPUTE O2 = FUNCTION ORD(RAW(2:1)) - 1
           COMPUTE O3 = FUNCTION ORD(RAW(3:1)) - 1
           DISPLAY "IMG " O1 " " O2 " " O3
           GOBACK.
       END PROGRAM G2UA05.
      *>--- test
      *> id: g2002-cd-usage-on-level-66
      *> rules: [2002-SR-13.16.58.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR1 - "The USAGE clause shall not be specified
      *> in a data description entry that has a level-number of 66 or
      *> 88." At 2002 the record description entries after a CD entry
      *> are ordinary data description entries (§2002:A.1.1.2), so the
      *> rule governs the CD record CR: the level-66 entry R writes a
      *> USAGE clause and is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UCD04.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR.
           05  C1 PIC X(2).
       66  R RENAMES C1 USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE "OK" TO C1.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-usage-on-level-88
      *> rules: [2002-SR-13.16.58.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR1 - "The USAGE clause shall not be specified
      *> in a data description entry that has a level-number of 66 or
      *> 88." At 2002 the record description entries after a CD entry
      *> are ordinary data description entries (§2002:A.1.1.2), so the
      *> rule governs the CD record CR: the level-88 entry C1-OK writes
      *> a USAGE clause and is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UCD03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT
           TEXT LENGTH IS CO-LEN
           STATUS KEY IS CO-STAT.
       01  CR.
           05  C1 PIC X(2).
               88  C1-OK VALUE "OK" USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE "OK" TO C1.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-condvar-index
      *> rules: [2002-SR-13.16.58.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR10 - "An elementary data item of class index,
      *> object, or pointer shall not be a conditional variable."
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CI is the only (so the first) record of the CD, so its VALUE
      *> is permitted by A.1.2.2 SR9; the level-88 entry under an index
      *> data item is what is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR05.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CI USAGE INDEX.
           88 CI-X VALUE 1.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-condvar-object-reference
      *> rules: [2002-SR-13.16.58.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR10 - "An elementary data item of class index,
      *> object, or pointer shall not be a conditional variable."
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CJ, the only record of the CD, is an object reference (class
      *> object); its level-88 entry is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR07.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CJ USAGE OBJECT REFERENCE.
           88 CJ-X VALUE 1.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2002-cd-condvar-pointer
      *> rules: [2002-SR-13.16.58.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR10 - "An elementary data item of class index,
      *> object, or pointer shall not be a conditional variable."
      *> The record description entries after an output CD are ordinary
      *> data description entries that implicitly redefine its record
      *> area (§2002:A.1.2.2 SR9), so the USAGE syntax rules reach them.
      *> CP, the only record of the CD, is a data-pointer (class
      *> pointer); its level-88 entry is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR06.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CO FOR OUTPUT.
       01  CP USAGE POINTER.
           88 CP-X VALUE 1.
       PROCEDURE DIVISION.
           STOP RUN.
