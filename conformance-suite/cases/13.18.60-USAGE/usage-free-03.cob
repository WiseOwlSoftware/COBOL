*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb452-function-pointer-at-2002
*> rules: [GR-13.18.60.4-26]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.60.4 GR26 / 8.5.2.7 - USAGE FUNCTION-POINTER is a COBOL-2014 introduction
*> (reserved-words.json FUNCTION-POINTER r2002=false r2014=true), so below 2014 the version-conformance pass
*> rejects it: COBOL0900, registry row usage-function-pointer-2014. The EDITION GATE is the half a
*> feature landing must re-measure - the same source compiles clean at 2014 and 2023 (the positive golden
*> conformance:cases/8.4.3.10-NULL-address-pointer-and-message-tag/pb452_set_function_pointer). kb/Work PB452.
IDENTIFICATION DIVISION.
FUNCTION-ID. NEGFPPRO IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L-R PIC 9(4).
PROCEDURE DIVISION RETURNING L-R.
END FUNCTION NEGFPPRO.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGFP01.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION NEGFPPRO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FP USAGE FUNCTION-POINTER TO NEGFPPRO.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
END PROGRAM NEGFP01.
*>--- test
*> id: pb452-function-pointer-unknown-prototype
*> rules: [GR-13.18.60.4-26]
*> portable: unverified
*>---
*> ISO 1989:2023 8.4.6.6, Scope of function-prototype-names - "Function-prototype-names referenced within a
*> source element shall be either the user-function-name of the containing function definition or a
*> function-prototype-name declared in the REPOSITORY paragraph." NOSUCHPROTO is neither, so 13.18.60.4
*> GR26's signature restriction would name nothing checkable. COBOL1958. kb/Work PB452.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGFP03.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FP USAGE FUNCTION-POINTER TO NOSUCHPROTO.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb452-function-pointer-without-to
*> rules: [GR-13.18.60.4-26, DOC-A.1-210]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.60.2 general format - FUNCTION-POINTER's `TO function-prototype-name-1` operand is
*> NOT bracketed (measured on the printed folio 503, where POINTER's and PROGRAM-POINTER's ARE), so the
*> phrase is REQUIRED and a bare USAGE FUNCTION-POINTER is nonconforming. 13.18.60.4 GR26 takes every
*> function-pointer's signature restriction from it. COBOL1958. kb/Work PB452.
*> (This file replaced `function-pointer-staged`, which pinned the COBOL0899 staged-loud non-support the
*> same PB452 landing removed - feedback_green_test_can_hold_a_gap_open.)
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGFP02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FP USAGE FUNCTION-POINTER.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: l1_usage_binary_storage
*> rules: [GR-13.18.60.4-4, DOC-A.1-205]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.4 GR4 — USAGE BINARY: computer storage allocation, alignment and
      *> representation of data (Annex A.1 item 205; docs/CONFORMANCE.md DOC-A.1-205).
      *>
      *> THE RULE. §2023:13.18.60.4 GR4: "The USAGE BINARY clause specifies that a radix of 2 is
      *> used to represent a numeric item in the storage of the computer. Each implementor
      *> specifies the precise effect of the USAGE BINARY clause upon the alignment and
      *> representation of the data item in the storage of the computer, including the
      *> representation of any algebraic sign. Sufficient computer storage shall be allocated
      *> by the implementor to contain the maximum range of values implied by the associated
      *> decimal picture character-string."
      *> Three obligations, one leg each: a WIDTH that is sufficient, an ALIGNMENT, and a
      *> REPRESENTATION including the sign.
      *>
      *> W - THE WIDTH LADDER, MEASURED AGAINST GR4'S OWN FLOOR rather than a convention.
      *>     The closing sentence makes a width WRONG if it cannot hold the picture's range:
      *>       S9(2)  -> max 99;                   1 byte holds -128..127        -> 1 suffices.
      *>       S9(4)  -> max 9 999;                1 byte cannot, 2 (32 767) can -> 2.
      *>       S9(9)  -> max 999 999 999;          2 cannot, 4 (2 147 483 647) can -> 4.
      *>       S9(18) -> max 10**18 - 1;           4 cannot, 8 (2**63 - 1 =
      *>                                           9 223 372 036 854 775 807) can -> 8.
      *>       S9(19) -> max 10**19 - 1;           8 CANNOT (10**19-1 > 2**63-1)  -> 16.
      *>     1/2/4/8/16 is therefore the SMALLEST byte ladder GR4 permits at these digit
      *>     counts, and FUNCTION BYTE-LENGTH (§2023:15.14.1 "an integer equal to the length of the
      *>     argument in bytes") reports it. The S9(19) leg is the one that fails on the
      *>     common "8 bytes for everything from 10 digits up" shortcut.
      *> SIGN - the width is SIGN-INDEPENDENT: S9(4) and 9(4) both answer 2. GR4 leaves this
      *>     to the implementor; WiseOwl COBOL's determination sets the boundary by the SIGNED
      *>     worst case so one picture never splits into two widths (the GR21 precedent, which
      *>     pins SIGNED and UNSIGNED to one length for the fixed-width binary usages).
      *> ALIGN - GR4's "alignment" obligation. WiseOwl COBOL's determination is NO alignment: the
      *>     binary leaf begins at the next byte and no implicit FILLER is generated, so
      *>     X(1) + S9(4) BINARY + X(1) is 1 + 2 + 1 = 4. An implementation aligning the
      *>     binary item to a 2-byte boundary answers 6 (1 + pad 1 + 2 + 1 + pad 1).
      *> BE - GR4's "representation ... including the representation of any algebraic sign".
      *>     Two's complement, MOST SIGNIFICANT BYTE FIRST. -1234 in 16 bits is
      *>     65 536 - 1234 = 64 302 = X"FB2E", so the group image holds X"FB" then X"2E".
      *>     FUNCTION ORD is 1-based (§2023:15.70.1 "The lowest ordinal position is 1") and the
      *>     native alphanumeric ordinal of a character is its code unit + 1, so the two bytes
      *>     read 251+1 = 252 and 46+1 = 47. A little-endian implementation answers "47 252".
      *>     The bytes are reached through a group move to an alphanumeric item, which
      *>     §2023:14.9.25.4 GR4 makes a byte transfer ("treated exactly as if it were an
      *>     alphanumeric to alphanumeric elementary move"), never a numeric conversion.
      *> RT - the same bytes decode back to the same value and leave the neighbours intact.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1UBIN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B2   PIC S9(2)  USAGE BINARY.
       01 B4   PIC S9(4)  USAGE BINARY.
       01 B9   PIC S9(9)  USAGE BINARY.
       01 B18  PIC S9(18) USAGE BINARY.
       01 B19  PIC S9(19) USAGE BINARY.
       01 U4   PIC  9(4)  USAGE BINARY.
       01 GB.
          05 GB-A PIC X(1) VALUE "a".
          05 GB-N PIC S9(4) USAGE BINARY VALUE -1234.
          05 GB-Z PIC X(1) VALUE "z".
       01 GB2.
          05 GB2-A PIC X(1).
          05 GB2-N PIC S9(4) USAGE BINARY.
          05 GB2-Z PIC X(1).
       01 XB   PIC X(4).
       01 OK   PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "W=" FUNCTION BYTE-LENGTH(B2)
               " " FUNCTION BYTE-LENGTH(B4)
               " " FUNCTION BYTE-LENGTH(B9)
               " " FUNCTION BYTE-LENGTH(B18)
               " " FUNCTION BYTE-LENGTH(B19)
           DISPLAY "SIGN=" FUNCTION BYTE-LENGTH(B4)
               " " FUNCTION BYTE-LENGTH(U4)
           DISPLAY "ALIGN=" FUNCTION BYTE-LENGTH(GB)
           MOVE GB TO XB
           DISPLAY "BE=" FUNCTION ORD(XB(2:1))
               " " FUNCTION ORD(XB(3:1))
           MOVE XB TO GB2
           MOVE "NO" TO OK
           IF GB2-N = -1234 AND GB2-A = "a" AND GB2-Z = "z"
               MOVE "YES" TO OK
           END-IF
           DISPLAY "RT=" OK
           GOBACK.
END PROGRAM L1UBIN01.
*>--- test
*> id: pb680-bit-record-area-below-2002
*> rules: [GR-13.18.60.4-5]
*> portable: unverified
*>---
      *> kb/Work PB680 - the NEGATIVE twin of pb680_bit_record_area_file_io. Boolean data (PICTURE symbol 1,
      *> USAGE BIT, 13.18.60.4 GR5) is a COBOL-2002 introduction, so a file record area described with it is
      *> refused at --std 85 with COBOL0900, exactly as the same item in WORKING-STORAGE is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB680NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "pb680_neg.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD FB.
       01 BR PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb3564_bit_record_filler_file_io
*> rules: [GR-13.18.60.4-5, GR-9.1.13.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3564 - THE IMPLICIT FILLER BITS OF A RECORD GROUP TRAVEL WITH THE RECORD.
      *> ISO 8.5.1.6.3: after a bit item in an alphanumeric group the bits that complete the byte "are implicitly
      *> described as a filler elementary bit data item", so a record group that holds a one-bit item and a character
      *> holds seven filler bits between them.  ISO 13.18.60.4 GR5: the bit item occupies bits of the record area.  A
      *> READ makes the record "accessible" in the record area, and a WRITE sends the record area, so the bytes of
      *> the record are the bytes of the group - filler bits included - and a record read from a file and written
      *> back is the same bytes (14.9.25.4 GR4: the group is moved as an alphanumeric item).
      *>
      *> HOW EACH LEG CAN FAIL.  The records below are written and read through a SECOND connector on the same
      *> physical file whose record is plain PIC X(2), so the expected number is the ORD of a byte computed from the
      *> bits by hand.  A filler without storage reads back as zero bits: READ ... INTO a working-storage group and
      *> WRITE ... FROM it would then write 0x80 / 0x40 where the file held 0xC1 / 0x7E, and a REWRITE of a record
      *> would lose the filler of the record it replaced the same way.  The abnormal paths share the codec: AT END
      *> after the last record (status 10), INVALID KEY on an absent relative record (status 23), and the status 35
      *> of an OPEN INPUT of a file that does not exist (9.1.13.6 5: a permanent error condition).
      *>
      *> DERIVATIONS (ORD of a byte is its value + 1):
      *>   R1  X"C142": 0xC1 = 1100 0001 -> GB = 1, filler 1000001; "B".   Copied through the group: ORD 194, 67.
      *>   R2  X"7E41": 0x7E = 0111 1110 -> GB = 0, filler 1111110; "A".   Copied: ORD 127, 66.
      *>   REL record 1 X"C142" rewritten as X"7E41": the filler of the new record is 1111110: ORD 127, 66.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3564IO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FRAW ASSIGN TO "pb3564_in.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-A.
           SELECT FGRP ASSIGN TO "pb3564_in.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT FOUT ASSIGN TO "pb3564_out.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-C.
           SELECT FOUTX ASSIGN TO "pb3564_out.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-A.
           SELECT FMISS ASSIGN TO "pb3564_missing.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-D.
           SELECT FREL ASSIGN TO "pb3564_rel.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK FILE STATUS IS ST-E.
       DATA DIVISION.
       FILE SECTION.
       FD FRAW.
       01 RAW-REC PIC X(2).
       FD FGRP.
       01 GRP-REC.
          05 GRP-B PIC 1 USAGE BIT.
          05 GRP-X PIC X.
       FD FOUT.
       01 OUT-REC.
          05 OUT-B PIC 1 USAGE BIT.
          05 OUT-X PIC X.
       FD FOUTX.
       01 OUTX-REC PIC X(2).
       FD FMISS.
       01 MISS-REC.
          05 MISS-B PIC 1 USAGE BIT.
          05 MISS-X PIC X.
       FD FREL.
       01 REL-REC.
          05 REL-B PIC 1 USAGE BIT.
          05 REL-X PIC X.
       WORKING-STORAGE SECTION.
       01 ST-A PIC XX.
       01 ST-B PIC XX.
       01 ST-C PIC XX.
       01 ST-D PIC XX.
       01 ST-E PIC XX.
       01 RK PIC 9(2).
       01 WS-G.
          05 WS-B PIC 1 USAGE BIT.
          05 WS-X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
      *> ===== S1 - sequential: write two records as bytes, read them as the group, copy them through a WS group =====
           OPEN OUTPUT FRAW
           MOVE X"C142" TO RAW-REC
           WRITE RAW-REC
           MOVE X"7E41" TO RAW-REC
           WRITE RAW-REC
           CLOSE FRAW
           DISPLAY "S1-W=" ST-A
           OPEN INPUT FGRP
           OPEN OUTPUT FOUT
           READ FGRP INTO WS-G
           DISPLAY "S1-R1=" ST-B " B=[" WS-B "] X=[" WS-X "] ORD=" FUNCTION ORD(WS-G(1:1))
           WRITE OUT-REC FROM WS-G
           READ FGRP
           DISPLAY "S1-R2=" ST-B " B=[" GRP-B "] X=[" GRP-X "] ORD=" FUNCTION ORD(GRP-REC(1:1))
           MOVE GRP-REC TO OUT-REC
           WRITE OUT-REC
           READ FGRP AT END DISPLAY "S1-R3=" ST-B END-READ
           CLOSE FGRP
           CLOSE FOUT
           DISPLAY "S1-C=" ST-C
           OPEN INPUT FOUTX
           READ FOUTX
           DISPLAY "S1-O1=" ST-A " " FUNCTION ORD(OUTX-REC(1:1)) "," FUNCTION ORD(OUTX-REC(2:1))
           READ FOUTX
           DISPLAY "S1-O2=" ST-A " " FUNCTION ORD(OUTX-REC(1:1)) "," FUNCTION ORD(OUTX-REC(2:1))
           READ FOUTX AT END DISPLAY "S1-O3=" ST-A END-READ
           CLOSE FOUTX
      *> ===== S2 - the status of an OPEN INPUT of a file that does not exist =====
           OPEN INPUT FMISS
           DISPLAY "S2-OPEN=" ST-D
      *> ===== S3 - relative: write, read back, rewrite, read back, and an absent record =====
           OPEN OUTPUT FREL
           MOVE 1 TO RK
           MOVE X"C142" TO REL-REC
           WRITE REL-REC
           DISPLAY "S3-W=" ST-E
           CLOSE FREL
           OPEN I-O FREL
           MOVE 1 TO RK
           READ FREL
           DISPLAY "S3-R1=" ST-E " B=[" REL-B "] X=[" REL-X "] ORD=" FUNCTION ORD(REL-REC(1:1))
           MOVE X"7E41" TO REL-REC
           REWRITE REL-REC
           DISPLAY "S3-RW=" ST-E
           MOVE X"4040" TO REL-REC
           MOVE 1 TO RK
           READ FREL
           DISPLAY "S3-R2=" ST-E " B=[" REL-B "] X=[" REL-X "] ORD=" FUNCTION ORD(REL-REC(1:1))
           MOVE 2 TO RK
           READ FREL INVALID KEY DISPLAY "S3-R3=" ST-E END-READ
           CLOSE FREL
           GOBACK.
END PROGRAM PB3564IO.
*>--- test
*> id: pb680_bit_record_area_file_io
*> rules: [GR-13.18.60.4-5, GR-9.1.13.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB680 - a USAGE BIT item in a FILE's record area (13.18.60.4 GR5: "bits shall be used to
      *> represent a boolean data item"). The record area is "a storage area associated with a file in which
      *> logical records from that file are made accessible" (9.1.2), so a bit item there occupies BITS of that
      *> area, packed high-order bit first from its first bit position (8.5.1.6.3), and a record is as many
      *> characters wide as those bits fill: ceil(bits / 8), with the trailing filler bits zero ("as needed to
      *> increase the number of bits to fill an integral number of characters", 8.5.1.6.3). Eight bits to the
      *> character is the implementor's 8.1.2 choice (CONFORMANCE.md, USAGE BIT determination). Before PB327's
      *> record-area channel an elementary BIT record area sent its '0'/'1' value CARRIER (eight characters,
      *> truncated to the one-character record) instead of its packed byte; the fix had no golden.
      *>
      *> HOW EACH LEG CAN FAIL. Every bit item below is WRITTEN through a connector whose record is the bit item,
      *> then READ through a SECOND connector on the same physical file whose record is plain PIC X, so the
      *> expected number is the ORD (ordinal position, 15.70.1; 'A' is 66) of a byte computed from the bits by hand:
      *> a sender that put the carrier characters on the file would read back ORD 49 or 50 ('1' or '0'), and one
      *> that wrote the wrong width would fail the AT END that follows the last record (9.1.13.4 item 1).
      *> The bit connector then reads the file back and must show the bits it wrote, and the same bits must come
      *> back through RELATIVE and INDEXED organizations, whose physical layout is the implementor's, only by value.
      *>
      *> DERIVATIONS (high-order bit first):
      *>   S1  01000001 = 0x41 -> ORD 66      10100101 = 0xA5 -> ORD 166
      *>   S2  010000010101 + 0000 = 0x41 0x50 -> ORD 66,81      111100001111 + 0000 = 0xF0 0xF0 -> ORD 241,241
      *>   S3  10101 + 000 = 0xA8 -> ORD 169      01010 + 000 = 0x50 -> ORD 81
      *>   S4  "Z" = 0x5A (ORD 91) then 10100101 = 0xA5 (ORD 166); "a" = 0x61 (ORD 98) then 00000001 = 0x01 (ORD 2)
      *>   S5  "Z" then 101 + 00000 = 0xA0 -> ORD 91,161 (the trailing partial byte of an alphanumeric group record
      *>       is padded to an integral number of characters by 8.5.1.6.3's last placement rule)
      *>   S7  SORT moves whole records: ascending on the alphanumeric key (a boolean item is not a legal key,
      *>       14.9.40.3 SR6 c) leaves A,B,C and each record's key byte equals its bit byte, so the ORDs are
      *>       66,66 / 67,67 / 68,68; the procedure form RELEASEs and RETURNs the same records, descending: C,B,A.
      *>       MERGE (14.9.24) interleaves two key-ordered inputs the same way: A,B,C,D -> 66,66 .. 69,69.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB680BITIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "pb680_s1.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT FBX ASSIGN TO "pb680_s1.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-X.
           SELECT F12 ASSIGN TO "pb680_s2.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT F12X ASSIGN TO "pb680_s2.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-X.
           SELECT F5 ASSIGN TO "pb680_s3.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT F5X ASSIGN TO "pb680_s3.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-X.
           SELECT FG ASSIGN TO "pb680_s4.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT FGX ASSIGN TO "pb680_s4.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-X.
           SELECT FG3 ASSIGN TO "pb680_s5.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT FG3X ASSIGN TO "pb680_s5.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-X.
           SELECT SI ASSIGN TO "pb680_s7i.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT SO ASSIGN TO "pb680_s7o.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT SOX ASSIGN TO "pb680_s7o.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-X.
           SELECT MA ASSIGN TO "pb680_s7a.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT MB ASSIGN TO "pb680_s7b.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT MO ASSIGN TO "pb680_s7m.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT MOX ASSIGN TO "pb680_s7m.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-X.
           SELECT SF ASSIGN TO "pb680_s7.wrk".
           SELECT FR ASSIGN TO "pb680_s8.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK FILE STATUS IS ST-B.
           SELECT FI ASSIGN TO "pb680_s9.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS IK FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD FB.
       01 BR PIC 1(8) USAGE BIT.
       FD FBX.
       01 BXR PIC X(1).
       FD F12.
       01 B12 PIC 1(12) USAGE BIT.
       FD F12X.
       01 B12X PIC X(2).
       FD F5.
       01 B5 PIC 1(5) USAGE BIT.
       FD F5X.
       01 B5X PIC X(1).
       FD FG.
       01 GR.
          05 GA PIC X.
          05 GB PIC 1(8) USAGE BIT.
       FD FGX.
       01 GXR PIC X(2).
       FD FG3.
       01 G3R.
          05 G3A PIC X.
          05 G3B PIC 1(3) USAGE BIT.
       FD FG3X.
       01 G3XR PIC X(2).
       FD SI.
       01 SIR.
          05 SIK PIC X.
          05 SIB PIC 1(8) USAGE BIT.
       FD SO.
       01 SOR.
          05 SOK PIC X.
          05 SOB PIC 1(8) USAGE BIT.
       FD SOX.
       01 SOXR PIC X(2).
       FD MA.
       01 MAR.
          05 MAK PIC X.
          05 MAB PIC 1(8) USAGE BIT.
       FD MB.
       01 MBR.
          05 MBK PIC X.
          05 MBB PIC 1(8) USAGE BIT.
       FD MO.
       01 MOR.
          05 MOK PIC X.
          05 MOB PIC 1(8) USAGE BIT.
       FD MOX.
       01 MOXR PIC X(2).
       SD SF.
       01 SFR.
          05 SFK PIC X.
          05 SFB PIC 1(8) USAGE BIT.
       FD FR.
       01 RR PIC 1(12) USAGE BIT.
       FD FI.
       01 IR.
          05 IK PIC X(2).
          05 IB PIC 1(8) USAGE BIT.
       WORKING-STORAGE SECTION.
       01 ST-B PIC XX.
       01 ST-X PIC XX.
       01 RK PIC 9(2).
       01 WS5 PIC 1(5) USAGE BIT.
       01 WS12 PIC 1(12) USAGE BIT.
       01 WSG.
          05 WSK PIC X.
          05 WSB PIC 1(8) USAGE BIT.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN SECTION.
      *> ===== S1 - an elementary 8-bit record =====
           OPEN OUTPUT FB.
           MOVE B"01000001" TO BR.
           WRITE BR.
           MOVE B"10100101" TO BR.
           WRITE BR.
           CLOSE FB.
           DISPLAY "S1-W=" ST-B.
           OPEN INPUT FBX.
           READ FBX.
           DISPLAY "S1-X1=" FUNCTION ORD(BXR).
           READ FBX.
           DISPLAY "S1-X2=" FUNCTION ORD(BXR).
           READ FBX AT END DISPLAY "S1-X3=" ST-X.
           CLOSE FBX.
           OPEN INPUT FB.
           READ FB.
           DISPLAY "S1-B1=[" BR "]".
           READ FB.
           DISPLAY "S1-B2=[" BR "]".
           CLOSE FB.
      *> ===== S2 - a 12-bit record: two characters, four zero filler bits =====
           OPEN OUTPUT F12.
           MOVE B"010000010101" TO B12.
           WRITE B12.
           MOVE B"111100001111" TO B12.
           WRITE B12.
           CLOSE F12.
           OPEN INPUT F12X.
           READ F12X.
           DISPLAY "S2-X1=" FUNCTION ORD(B12X(1:1)) "," FUNCTION ORD(B12X(2:1)).
           READ F12X.
           DISPLAY "S2-X2=" FUNCTION ORD(B12X(1:1)) "," FUNCTION ORD(B12X(2:1)).
           READ F12X AT END DISPLAY "S2-X3=" ST-X.
           CLOSE F12X.
           OPEN INPUT F12.
           READ F12.
           DISPLAY "S2-B1=[" B12 "]".
           READ F12.
           DISPLAY "S2-B2=[" B12 "]".
           CLOSE F12.
      *> ===== S3 - a 5-bit record sent WRITE FROM and received READ INTO =====
           OPEN OUTPUT F5.
           MOVE B"10101" TO WS5.
           WRITE B5 FROM WS5.
           MOVE B"01010" TO WS5.
           WRITE B5 FROM WS5.
           CLOSE F5.
           OPEN INPUT F5X.
           READ F5X.
           DISPLAY "S3-X1=" FUNCTION ORD(B5X).
           READ F5X.
           DISPLAY "S3-X2=" FUNCTION ORD(B5X).
           READ F5X AT END DISPLAY "S3-X3=" ST-X.
           CLOSE F5X.
           OPEN INPUT F5.
           MOVE B"00000" TO WS5.
           READ F5 INTO WS5.
           DISPLAY "S3-B1=[" WS5 "]".
           READ F5 INTO WS5.
           DISPLAY "S3-B2=[" WS5 "]".
           CLOSE F5.
      *> ===== S4 - an alphanumeric group with a bit leaf beside it =====
           OPEN OUTPUT FG.
           MOVE "Z" TO GA.
           MOVE B"10100101" TO GB.
           WRITE GR.
           MOVE "a" TO GA.
           MOVE B"00000001" TO GB.
           WRITE GR.
           CLOSE FG.
           OPEN INPUT FGX.
           READ FGX.
           DISPLAY "S4-X1=" FUNCTION ORD(GXR(1:1)) "," FUNCTION ORD(GXR(2:1)).
           READ FGX.
           DISPLAY "S4-X2=" FUNCTION ORD(GXR(1:1)) "," FUNCTION ORD(GXR(2:1)).
           READ FGX AT END DISPLAY "S4-X3=" ST-X.
           CLOSE FGX.
           OPEN INPUT FG.
           READ FG.
           DISPLAY "S4-B1=" GA "[" GB "]".
           READ FG.
           DISPLAY "S4-B2=" GA "[" GB "]".
           CLOSE FG.
      *> ===== S5 - the same group ending in a partial byte =====
           OPEN OUTPUT FG3.
           MOVE "Z" TO G3A.
           MOVE B"101" TO G3B.
           WRITE G3R.
           CLOSE FG3.
           OPEN INPUT FG3X.
           READ FG3X.
           DISPLAY "S5-X1=" FUNCTION ORD(G3XR(1:1)) "," FUNCTION ORD(G3XR(2:1)).
           READ FG3X AT END DISPLAY "S5-X2=" ST-X.
           CLOSE FG3X.
           OPEN INPUT FG3.
           READ FG3.
           DISPLAY "S5-B1=" G3A "[" G3B "]".
           CLOSE FG3.
      *> ===== S7 - SORT: USING/GIVING, then INPUT/OUTPUT PROCEDURE =====
           OPEN OUTPUT SI.
           MOVE "C" TO SIK.
           MOVE B"01000011" TO SIB.
           WRITE SIR.
           MOVE "A" TO SIK.
           MOVE B"01000001" TO SIB.
           WRITE SIR.
           MOVE "B" TO SIK.
           MOVE B"01000010" TO SIB.
           WRITE SIR.
           CLOSE SI.
           SORT SF ON ASCENDING KEY SFK USING SI GIVING SO.
           OPEN INPUT SOX.
           PERFORM 3 TIMES
               READ SOX
               DISPLAY "S7-X=" FUNCTION ORD(SOXR(1:1)) ","
                   FUNCTION ORD(SOXR(2:1))
           END-PERFORM.
           READ SOX AT END DISPLAY "S7-X4=" ST-X.
           CLOSE SOX.
           SORT SF ON DESCENDING KEY SFK
               INPUT PROCEDURE IS S7-IN OUTPUT PROCEDURE IS S7-OUT.
      *> MERGE of two key-ordered inputs (A,C and B,D) into one: A,B,C,D, each with its own bit byte.
           OPEN OUTPUT MA.
           MOVE "A" TO MAK.
           MOVE B"01000001" TO MAB.
           WRITE MAR.
           MOVE "C" TO MAK.
           MOVE B"01000011" TO MAB.
           WRITE MAR.
           CLOSE MA.
           OPEN OUTPUT MB.
           MOVE "B" TO MBK.
           MOVE B"01000010" TO MBB.
           WRITE MBR.
           MOVE "D" TO MBK.
           MOVE B"01000100" TO MBB.
           WRITE MBR.
           CLOSE MB.
           MERGE SF ON ASCENDING KEY SFK USING MA MB GIVING MO.
           OPEN INPUT MOX.
           PERFORM 4 TIMES
               READ MOX
               DISPLAY "S7-M=" FUNCTION ORD(MOXR(1:1)) ","
                   FUNCTION ORD(MOXR(2:1))
           END-PERFORM.
           READ MOX AT END DISPLAY "S7-M5=" ST-X.
           CLOSE MOX.
           GO TO S8-REL.
       S7-IN SECTION.
           OPEN INPUT SI.
           PERFORM UNTIL EOF-SW = "Y"
               READ SI INTO WSG AT END MOVE "Y" TO EOF-SW
                   NOT AT END RELEASE SFR FROM WSG
               END-READ
           END-PERFORM.
           CLOSE SI.
       S7-OUT SECTION.
           MOVE "N" TO EOF-SW.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SF INTO WSG AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "S7-R=" WSK "[" WSB "]"
               END-RETURN
           END-PERFORM.
      *> ===== S8 - RELATIVE: write, random read, rewrite, sequential read =====
       S8-REL SECTION.
           OPEN OUTPUT FR.
           MOVE 1 TO RK.
           MOVE B"010000010101" TO WS12.
           WRITE RR FROM WS12.
           MOVE 3 TO RK.
           MOVE B"111100001111" TO RR.
           WRITE RR.
           DISPLAY "S8-W=" ST-B.
           CLOSE FR.
           OPEN I-O FR.
           MOVE 3 TO RK.
           READ FR.
           DISPLAY "S8-R3=" ST-B "[" RR "]".
           MOVE 1 TO RK.
           MOVE B"101010100101" TO RR.
           REWRITE RR.
           DISPLAY "S8-RW=" ST-B.
           MOVE 1 TO RK.
           MOVE ZERO TO WS12.
           READ FR INTO WS12.
           DISPLAY "S8-R1=" ST-B "[" WS12 "]".
           MOVE "N" TO EOF-SW.
           MOVE 1 TO RK.
           START FR KEY IS EQUAL TO RK.
           PERFORM UNTIL EOF-SW = "Y"
               READ FR NEXT AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "S8-N" RK "=[" RR "]"
               END-READ
           END-PERFORM.
           CLOSE FR.
      *> ===== S9 - INDEXED: write, random read, rewrite, key-order read =====
           OPEN OUTPUT FI.
           MOVE "AB" TO IK.
           MOVE B"01000011" TO IB.
           WRITE IR.
           MOVE "AA" TO IK.
           MOVE B"11110000" TO IB.
           WRITE IR.
           DISPLAY "S9-W=" ST-B.
           CLOSE FI.
           OPEN I-O FI.
           MOVE "AB" TO IK.
           READ FI.
           DISPLAY "S9-R=" ST-B "[" IB "]".
           MOVE B"00001111" TO IB.
           REWRITE IR.
           DISPLAY "S9-RW=" ST-B.
           MOVE "N" TO EOF-SW.
           MOVE LOW-VALUES TO IK.
           START FI KEY IS NOT LESS THAN IK.
           PERFORM UNTIL EOF-SW = "Y"
               READ FI NEXT AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "S9-N" IK "=[" IB "]"
               END-READ
           END-PERFORM.
           CLOSE FI.
           GOBACK.
END PROGRAM PB680BITIO.
*>--- test
*> id: pb680_bit_record_area_line_sequential
*> rules: [GR-13.18.60.4-5, GR-9.1.13.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB680 - the LINE SEQUENTIAL organization (COBOL-2023, ORGANIZATION clause 12.4.5.10.3 GR2) of a
      *> file whose record area is a USAGE BIT item (13.18.60.4 GR5), the line-delimited twin of
      *> pb680_bit_record_area_file_io. The record is ONE character wide (8 bits, 8.5.1.6.3, 8 bits to the
      *> character being the 8.1.2 implementor choice), the character is that of the packed bits, high-order bit
      *> first: 01000010 = 0x42 = 'B', ORD 67 (15.70.1; 'A' is 66). The byte is printable on purpose, because a
      *> line-delimited file's record terminator and its treatment of control characters are the implementor's.
      *> A sender that wrote the '0'/'1' carrier would read back ORD 49 or 50, and one that wrote the wrong width
      *> would not leave the AT END (9.1.13.4 item 1, status 10) where it is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB680BITLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FL ASSIGN TO "pb680_ls.dat" ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT FLX ASSIGN TO "pb680_ls.dat" ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD FL.
       01 LR PIC 1(8) USAGE BIT.
       FD FLX.
       01 LXR PIC X(1).
       WORKING-STORAGE SECTION.
       01 ST-B PIC XX.
       01 ST-X PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT FL.
           MOVE B"01000010" TO LR.
           WRITE LR.
           CLOSE FL.
           DISPLAY "LS-W=" ST-B.
           OPEN INPUT FLX.
           READ FLX.
           DISPLAY "LS-X1=" FUNCTION ORD(LXR).
           READ FLX AT END DISPLAY "LS-X2=" ST-X.
           CLOSE FLX.
           OPEN INPUT FL.
           READ FL.
           DISPLAY "LS-B1=[" LR "]".
           READ FL AT END DISPLAY "LS-B2=" ST-B.
           CLOSE FL.
           GOBACK.
END PROGRAM PB680BITLS.
*>--- test
*> id: pb680_bit_record_area_file_exceptions
*> rules: [GR-13.18.60.4-5, GR-9.1.13.4-1, GR-9.1.13.5-2, GR-9.1.13.5-3, GR-9.1.14-2, GR-9.1.14-3, GR-14.9.30.4-18, GR-14.9.30.4-29, GR-14.9.30.4-32, GR-14.9.35.4-14, GR-14.9.41.4-9, GR-14.9.51.4-15]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB680, the ABNORMAL half - the exception paths of a file whose record area is a USAGE BIT item
      *> (13.18.60.4 GR5; the success half is pb680_bit_record_area_file_io). A bit record is as wide as the bits
      *> fill, ceil(bits / 8) characters (8.5.1.6.3; 8 bits to the character is the 8.1.2 implementor choice,
      *> CONFORMANCE.md), so the 16-bit record below is TWO characters wide and the one-character physical file
      *> written through a PIC X connector is SHORTER than that record. Each leg states the rule that gives its
      *> I-O status; none of the values is read from a run.
      *>
      *>   X1  OPEN INPUT of the existing one-byte file: 00 (9.1.13.2 item 1).
      *>   X2  READ of that one byte into the two-byte bit record: "the physical record from the file is shorter
      *>       than or longer than the minimum or maximum length of records allowed for the fixed file
      *>       attributes" -> 04 (9.1.13.2 item 3). Were the record one character wide (the carrier truncation
      *>       PB680 records) the read would be 00 and the next READ would end the file.
      *>   X3  the next READ finds no next logical record: AT END, 10 (9.1.13.4 item 1), and the AT END phrase runs.
      *>   X4  READ on the now CLOSED connector: 47 (9.1.13.7 item 7).
      *>   X5  WRITE on a connector that is not open in the extend or output mode: 48 (9.1.13.7 item 8 a).
      *>   X6  CLOSE on a connector that is not open: 42 (9.1.13.7 item 2).
      *>   X7  OPEN of a connector already open: 41 (9.1.13.7 item 1).
      *>   X8  WRITE on a connector open INPUT: 48 again; the record is not written.
      *>   X9  after X8 the file is untouched, so a fresh read is the same short read: 04.
      *>   X10 a second READ, now of the file's end: the AT END condition, 10 (9.1.13.4 item 1), and the AT END
      *>       phrase runs (X10-ATEND).
      *>   X10B the READ after that at-end READ: "The preceding READ statement referencing that file connector was
      *>       unsuccessful" -> 46 (9.1.13.7 item 6 b), not a second AT END (X10B-NOVALID).
      *>   X11 OPEN INPUT of a physical file that is not present and not OPTIONAL: 35 (9.1.13.6 item 5).
      *>   X12 AT END phrase specified: it runs and "no other applicable exception processing statements shall be
      *>       executed" (9.1.13.1), so the USE declarative of that file does NOT run: N stays 0.
      *>   X13 the declarative count after X12 (N=0, the proof that the phrase displaced the declarative).
      *>   X14 the same at-end condition with NO AT END phrase: the USE declarative IS the applicable exception
      *>       processing statement (9.1.12 item 2), so it runs once: N = 1. Status 1x is not fatal (9.1.13.1), so
      *>       execution continues.
      *> The 3x and 4x statuses are fatal exception conditions (9.1.13.1); the implementor chooses the action when
      *> no applicable statement exists, and WiseOwl COBOL continues when the file has a FILE STATUS clause
      *> (CONFORMANCE.md A.1 item 103), which FB and FM have.
      *> Every status has a FILE STATUS data item except FDD, whose absence is what makes the USE declarative
      *> the only observer.
      *>
      *> THE INVALID KEY HALF. A RELATIVE file FR and an INDEXED file FI whose record area is a USAGE BIT item are
      *> driven to each invalid key condition they can answer. 9.1.14: when the condition occurs "the file is not
      *> affected"; with an INVALID KEY phrase "any applicable exception processing statements are not executed"
      *> and the phrase runs; without one the USE declarative on the file runs and control then goes to the end of
      *> the statement. The declarative below counts into ND, so a leg with the phrase leaves ND alone and a leg
      *> without it adds 1. An unsuccessful WRITE or REWRITE leaves "the content of the record area unaffected"
      *> (14.9.51.4 GR15, 14.9.35.4 GR14): the bit record DISPLAYs the value MOVEd to it before the statement.
      *>
      *>   Y1  WRITE of relative key 3 again, INVALID KEY phrase: 22 (9.1.13.5 item 2 a); phrase runs; ND stays 0;
      *>       the bit record area still shows what was moved.
      *>   Y2  the same WRITE with no phrase: 22; the declarative runs: ND = 1.
      *>   Y3  random READ of relative key 2, which is not in the file: 23 (9.1.13.5 item 3 a, 14.9.30.4 GR29);
      *>       INVALID KEY runs, NOT INVALID KEY does not; ND stays 1.
      *>   Y4  the same READ with no phrase: 23; ND = 2.
      *>   Y5  REWRITE of key 2 (14.9.35.4 GR21): 23; the phrase runs; the record area is unaffected (GR14).
      *>   Y6  START with key 5 (14.9.41.4 GR9 c): 23. Then READ of key 1 and key 3: the file kept its ORIGINAL
      *>       records (the duplicate WRITE did not replace key 3, the REWRITE did not create key 2): 00 with
      *>       NOT INVALID KEY running (9.1.14, the condition does not exist); READ NEXT after key 3: AT END, 10.
      *>   Z1  WRITE of the prime key "AB" again: 22 (9.1.13.5 item 2 b), phrase runs, record area unaffected.
      *>   Z2  the same with no phrase: 22; the declarative runs: ND = 3.
      *>   Z3  random READ of key "ZZ" (14.9.30.4 GR32): 23; the phrase runs. Z4 the same with no phrase: 23, ND = 4.
      *>   Z5  REWRITE of key "ZZ" (IK is set again first: after the unsuccessful READs Z3 and Z4 the record area is undefined, 14.9.30.4 GR18): 23, record area unaffected. Z6 START with key "ZZ": 23.
      *>   Z7  READ of key "AB" returns the original record, not the duplicate WRITE's; READ NEXT: AT END, 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB680BITEX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "pb680_ex.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT FW ASSIGN TO "pb680_ex.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-W.
           SELECT FM ASSIGN TO "pb680_missing.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-M.
           SELECT FDD ASSIGN TO "pb680_decl.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT FR ASSIGN TO "pb680_exr.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK FILE STATUS IS ST-R.
           SELECT FI ASSIGN TO "pb680_exi.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS IK FILE STATUS IS ST-I.
       DATA DIVISION.
       FILE SECTION.
       FD FB.
       01 BR PIC 1(16) USAGE BIT.
       FD FW.
       01 WR PIC X(1).
       FD FM.
       01 MR PIC 1(8) USAGE BIT.
       FD FDD.
       01 DR PIC 1(8) USAGE BIT.
       FD FR.
       01 RR PIC 1(12) USAGE BIT.
       FD FI.
       01 IR.
          05 IK PIC X(2).
          05 IB PIC 1(8) USAGE BIT.
       WORKING-STORAGE SECTION.
       01 ST-B PIC XX.
       01 ST-W PIC XX.
       01 ST-M PIC XX.
       01 ST-R PIC XX.
       01 ST-I PIC XX.
       01 RK PIC 9(2).
       01 N PIC 9 VALUE 0.
       01 ND PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FDD.
       D1P.
           ADD 1 TO N.
           DISPLAY "DECL".
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FR FI.
       D2P.
           ADD 1 TO ND.
           DISPLAY "DECL2".
       END DECLARATIVES.
       MAIN SECTION.
           OPEN OUTPUT FW.
           MOVE "A" TO WR.
           WRITE WR.
           CLOSE FW.
           OPEN INPUT FB.
           DISPLAY "X1-OPEN=" ST-B.
           READ FB.
           DISPLAY "X2-SHORT=" ST-B.
           READ FB AT END DISPLAY "X3-ATEND=" ST-B.
           CLOSE FB.
           READ FB.
           DISPLAY "X4-READ-CLOSED=" ST-B.
           WRITE BR.
           DISPLAY "X5-WRITE-CLOSED=" ST-B.
           CLOSE FB.
           DISPLAY "X6-CLOSE-CLOSED=" ST-B.
           OPEN INPUT FB.
           OPEN INPUT FB.
           DISPLAY "X7-REOPEN=" ST-B.
           MOVE B"0000000011111111" TO BR.
           WRITE BR.
           DISPLAY "X8-WRITE-INPUT=" ST-B.
           CLOSE FB.
           OPEN INPUT FB.
           READ FB.
           DISPLAY "X9-REREAD=" ST-B.
           READ FB AT END DISPLAY "X10-ATEND=" ST-B.
           READ FB.
           DISPLAY "X10B-NOVALID=" ST-B.
           CLOSE FB.
           OPEN INPUT FM.
           DISPLAY "X11-MISSING=" ST-M.
           OPEN OUTPUT FDD.
           MOVE B"01000001" TO DR.
           WRITE DR.
           CLOSE FDD.
           OPEN INPUT FDD.
           READ FDD.
           READ FDD AT END DISPLAY "X12-PHRASE".
           DISPLAY "X13-N=" N.
           CLOSE FDD.
           OPEN INPUT FDD.
           READ FDD.
           READ FDD.
           DISPLAY "X14-N=" N.
           CLOSE FDD.
      *> ===== Y - RELATIVE file, 12-bit record area =====
           OPEN OUTPUT FR.
           MOVE 1 TO RK.
           MOVE B"010000010101" TO RR.
           WRITE RR.
           MOVE 3 TO RK.
           MOVE B"111100001111" TO RR.
           WRITE RR.
           DISPLAY "Y0-W=" ST-R.
           MOVE B"000011110000" TO RR.
           WRITE RR INVALID KEY DISPLAY "Y1-INVALID=" ST-R "[" RR "]"
               NOT INVALID KEY DISPLAY "Y1-NOT".
           DISPLAY "Y1-ND=" ND.
           WRITE RR.
           DISPLAY "Y2-DUP=" ST-R "[" RR "] ND=" ND.
           CLOSE FR.
           OPEN I-O FR.
           MOVE 2 TO RK.
           READ FR INVALID KEY DISPLAY "Y3-INVALID=" ST-R
               NOT INVALID KEY DISPLAY "Y3-NOT".
           DISPLAY "Y3-ND=" ND.
           READ FR.
           DISPLAY "Y4-NOKEY=" ST-R " ND=" ND.
           MOVE B"101010100101" TO RR.
           REWRITE RR INVALID KEY DISPLAY "Y5-INVALID=" ST-R "[" RR "]"
               NOT INVALID KEY DISPLAY "Y5-NOT".
           MOVE 5 TO RK.
           START FR KEY IS EQUAL TO RK INVALID KEY
               DISPLAY "Y6-START=" ST-R.
           MOVE 1 TO RK.
           MOVE ZERO TO RR.
           READ FR INVALID KEY DISPLAY "Y6-R1-INVALID"
               NOT INVALID KEY DISPLAY "Y6-R1=" ST-R "[" RR "]".
           MOVE 2 TO RK.
           READ FR INVALID KEY DISPLAY "Y6-R2=" ST-R.
           MOVE 3 TO RK.
           READ FR INVALID KEY DISPLAY "Y6-R3-INVALID"
               NOT INVALID KEY DISPLAY "Y6-R3=" ST-R "[" RR "]".
           READ FR NEXT AT END DISPLAY "Y6-END=" ST-R.
           DISPLAY "Y6-ND=" ND.
           CLOSE FR.
      *> ===== Z - INDEXED file, 2-character key then an 8-bit leaf =====
           OPEN OUTPUT FI.
           MOVE "AB" TO IK.
           MOVE B"01000011" TO IB.
           WRITE IR.
           MOVE "AA" TO IK.
           MOVE B"11110000" TO IB.
           WRITE IR.
           DISPLAY "Z0-W=" ST-I.
           MOVE "AB" TO IK.
           MOVE B"00000001" TO IB.
           WRITE IR INVALID KEY DISPLAY "Z1-INVALID=" ST-I "[" IB "]"
               NOT INVALID KEY DISPLAY "Z1-NOT".
           WRITE IR.
           DISPLAY "Z2-DUP=" ST-I "[" IB "] ND=" ND.
           CLOSE FI.
           OPEN I-O FI.
           MOVE "ZZ" TO IK.
           READ FI INVALID KEY DISPLAY "Z3-INVALID=" ST-I
               NOT INVALID KEY DISPLAY "Z3-NOT".
           READ FI.
           DISPLAY "Z4-NOKEY=" ST-I " ND=" ND.
           MOVE "ZZ" TO IK.
           MOVE B"00001111" TO IB.
           REWRITE IR INVALID KEY DISPLAY "Z5-INVALID=" ST-I "[" IB "]"
               NOT INVALID KEY DISPLAY "Z5-NOT".
           START FI KEY IS EQUAL TO IK INVALID KEY
               DISPLAY "Z6-START=" ST-I.
           MOVE "AB" TO IK.
           MOVE ZERO TO IB.
           READ FI INVALID KEY DISPLAY "Z7-INVALID"
               NOT INVALID KEY DISPLAY "Z7-R=" ST-I "[" IB "]".
           READ FI NEXT AT END DISPLAY "Z7-END=" ST-I.
           DISPLAY "Z7-ND=" ND.
           CLOSE FI.
           GOBACK.
END PROGRAM PB680BITEX.
*>--- test
*> id: pb43_usage_bit_occupies_bits
*> rules: [GR-13.18.60.4-5, RV-15.50.4-5]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO 13.18.60.4 GR5 - "The USAGE BIT clause specifies that BITS SHALL BE
      *> USED to represent a boolean data item. A data item described with USAGE BIT
      *> is a bit data item. The alignment of a data item described with USAGE BIT is
      *> specified in 8.5.1.6.3." (fix-queue PB43; design D19.)
      *>
      *> WiseOwl COBOL stored USAGE BIT one '0'/'1' CHARACTER per bit and justified it
      *> with 13.18.40.4 GR14, which really does say "Each boolean character can be
      *> represented in storage as a bit, an alphanumeric character, or a national
      *> character". But GR14 lists the AVAILABLE representations; the USAGE clause
      *> SELECTS one, and both selections are mandatory:
      *>   - no USAGE clause -> 13.18.60.3 SR13(b) implies USAGE DISPLAY, and GR7
      *>     makes DISPLAY "an alphanumeric coded character set" -> one character per
      *>     boolean position is REQUIRED (the PLAIN- lines below, unchanged);
      *>   - USAGE BIT -> bits, aligned per 8.5.1.6.3 (everything else below).
      *>
      *> 8.5.1.6.3 IS A LAYOUT RULE, NOT A SUM, and SPLIT is the case that proves it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB43BITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> A bit item after a CHARACTER item: 8.5.1.6.3 - "Alignment of all other bit
      *> data items within a record, when a SYNCHRONIZED clause is not specified, is
      *> at the first bit position of the first available byte." -> byte 3. It is the
      *> last item of an alphanumeric-group
      *> record, so 8.5.1.6.3 adds trailing filler "to fill an integral number of
      *> characters" -> 1 char. 15.50.4 r5 requires that filler be COUNTED. 3+1 = 4.
       01 W-MIX.
          05 M1 PIC X(3) VALUE "ABC".
          05 M2 PIC 1(5) USAGE BIT VALUE B"10101".
      *> Two ADJACENT same-level bit items: the second is "immediately following an
      *> elementary bit data item of the same level", so it takes the NEXT BIT
      *> POSITION and they SHARE a byte. 5+3 bits = 1 character position.
      *> NOTE it is NOT a bit group item: 13.18.29.4 GR3 makes a group with no
      *> GROUP-USAGE clause an ALPHANUMERIC group item, so 15.50.4 r3 applies (
      *> character positions), not r1 (boolean positions).
       01 W-ADJ.
          05 J1 PIC 1(5) USAGE BIT.
          05 J2 PIC 1(3) USAGE BIT.
      *> THE DISCRIMINATOR. Two 3-bit items SEPARATED by a character item are two
      *> separate runs - the character item breaks the same-level adjacency - so each
      *> takes its own byte: 1+1+1 = 3. "Sum the bits then round once" gives
      *> 3+8+3 = 14 bits -> 2, which is what a naive fix would have returned.
       01 W-SPLIT.
          05 S1 PIC 1(3) USAGE BIT.
          05 S2 PIC X(1).
          05 S3 PIC 1(3) USAGE BIT.
      *> An ELEMENTARY bit item. 15.50.4 r1 gives its LENGTH in BOOLEAN positions
      *> (8), while it OCCUPIES 1 byte - the two are different questions and used to
      *> be the same number, which is exactly why the defect was invisible.
       01 W-ELEM PIC 1(8) USAGE BIT VALUE B"11000001".
      *> NO USAGE CLAUSE - the GR7 half. Unchanged, and required to be.
       01 W-PLAIN.
          05 P1 PIC X(3).
          05 P2 PIC 1(5).
       01 W-IMG PIC X(4).
       01 W-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "MIX=" FUNCTION LENGTH(W-MIX).
           DISPLAY "MIX-BYTES=" FUNCTION BYTE-LENGTH(W-MIX).
           DISPLAY "ADJ=" FUNCTION LENGTH(W-ADJ).
           DISPLAY "SPLIT=" FUNCTION LENGTH(W-SPLIT).
           DISPLAY "ELEM-LEN=" FUNCTION LENGTH(W-ELEM).
           DISPLAY "ELEM-BYTES=" FUNCTION BYTE-LENGTH(W-ELEM).
           DISPLAY "PLAIN=" FUNCTION LENGTH(W-PLAIN).
      *> THE IMAGE MUST AGREE WITH THE LENGTH, which is the half that makes this a
      *> representation change rather than an arithmetic one. A group move transfers
      *> the group's 4 character positions: "ABC" plus ONE packed byte. 8.5.1.6.3
      *> numbers bit positions from "the first bit position", so boolean position 1
      *> is the HIGH-ORDER bit: B"10101" packs to 10101000 = 168, filler zero.
      *> ORD is 1-based (15.70), hence the -1.
           MOVE W-MIX TO W-IMG.
           COMPUTE W-N = FUNCTION ORD(W-IMG(4:1)) - 1.
           DISPLAY "PACKED=" W-N.
      *> And it ROUND-TRIPS: the packed image back into the group restores both
      *> fields, so the codec is reversible rather than merely narrower.
           MOVE SPACES TO M1
           MOVE "00000" TO M2
           MOVE W-IMG TO W-MIX.
           DISPLAY "RT=[" M1 "][" M2 "]".
           GOBACK.
END PROGRAM PB43BITS.
*>--- test
*> id: l1_usage_computational_identity
*> rules: [GR-13.18.60.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.4 GR6 — USAGE COMPUTATIONAL: the implementor's radix
      *> and format, the alignment and representation including the algebraic
      *> sign, and the range of values the item may hold (Annex A.1 item 208;
      *> docs/CONFORMANCE.md DOC-A.1-208).
      *>
      *> THE RULE. §2023:13.18.60.4 GR6: "The USAGE COMPUTATIONAL clause specifies
      *> that a radix and format specified by the implementor is used to
      *> represent a numeric item in the storage of the computer. Each
      *> implementor specifies the precise effect of the USAGE COMPUTATIONAL
      *> clause upon the alignment and representation of the data item in the
      *> storage of the computer, including the representation of any
      *> algebraic sign, and upon the range of values that the data item may
      *> hold."
      *> THREE determinations, one leg group each: FORMAT+ALIGNMENT (W),
      *> REPRESENTATION INCLUDING THE SIGN (BE, IDENT), RANGE (HOLD, SIZE,
      *> KEEP).
      *>
      *> THE DETERMINATION, docs/CONFORMANCE.md DOC-A.1-208: COMPUTATIONAL
      *> (and its COMP synonym) is "identical to USAGE BINARY — radix 2, the
      *> item 205 width ladder and byte order, the same PICTURE-digit-count
      *> truncation discipline". DOC-A.1-205 supplies what that inherits: a
      *> two's-complement integer of the item's UNSCALED value, MOST
      *> SIGNIFICANT BYTE FIRST, 2 bytes for 3-4 digits, no alignment padding.
      *> This golden's job is to MEASURE that identity rather than restate it,
      *> because "identical to BINARY" is precisely the kind of claim that can
      *> rot into two code paths that agree on the common cases.
      *> §2023:13.18.60.3 SR6 supplies the second spelling: "COMP is an
      *> abbreviation for COMPUTATIONAL." The vendor synonym COMP-4 is
      *> deliberately NOT written here — it is not an ISO word, and a
      *> strict-conformance golden should not depend on one.
      *>
      *> W — width and alignment. All three spellings of the same picture
      *>     answer 2 (DOC-A.1-205: 3-4 digits -> 2 bytes). FUNCTION
      *>     BYTE-LENGTH is §2023:15.14.1, "an integer equal to the length of the
      *>     argument in bytes".
      *> BE — representation INCLUDING THE SIGN, on the COMPUTATIONAL item.
      *>     -1234 in 16 bits two's complement is 65 536 - 1234 = 64 302 =
      *>     X"FB2E", most significant byte first, so the group image holds
      *>     X"FB" then X"2E". FUNCTION ORD is 1-based (§2023:15.70.1, "The lowest
      *>     ordinal position is 1") and the native alphanumeric ordinal of a
      *>     character is its code unit + 1, so the two bytes read 251+1 = 252
      *>     and 46+1 = 47. A little-endian implementation answers "47 252"; a
      *>     sign-magnitude or packed representation answers neither. The
      *>     bytes are reached through a GROUP move to an alphanumeric item,
      *>     which §2023:14.9.25.4 GR4 makes a byte transfer ("treated exactly as
      *>     if it were an alphanumeric to alphanumeric elementary move"),
      *>     never a numeric conversion.
      *> IDENT — the identity claim itself, and the leg no earlier golden
      *>     carries: the same picture and the same value at COMPUTATIONAL, at
      *>     COMP and at BINARY produce the SAME four bytes, neighbours
      *>     included. conformance:cases/13.18.60-USAGE/l1_usage_binary_storage pins the
      *>     BINARY side alone; this is the side that says COMPUTATIONAL did
      *>     not drift away from it.
      *> HOLD / SIZE / KEEP — the RANGE determination, which is the one that
      *>     distinguishes DOC-A.1-208's COMP from its COMP-5 neighbour.
      *>     COMP's range is the PICTURE's digit count, so PIC S9(4) holds
      *>     9 999 (HOLD) and 10 000 is out of range: §2023:14.7.5 case 3 makes the
      *>     size error condition exist "if, after radix point alignment and
      *>     any applicable rounding specifications, the result of an
      *>     arithmetic statement is further from zero than permitted for the
      *>     associated resultant data item", so the ON SIZE ERROR phrase is
      *>     taken (SIZE). An implementation that gave COMPUTATIONAL its
      *>     CONTAINER's range — the documented COMP-5 discipline, a different
      *>     usage — would store 10 000 in those same two bytes and answer
      *>     SIZE=NO. KEEP is §2023:14.7.5's own consequence for the taken phrase:
      *>     "the content of that resultant identifier is not changed from the
      *>     content that existed at the start of the execution of the
      *>     arithmetic statement", so RNG still holds the 9 999 put there
      *>     before the COMPUTE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1UCMP01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CU  PIC S9(4) USAGE COMPUTATIONAL.
       01 CA  PIC S9(4) USAGE COMP.
       01 BN  PIC S9(4) USAGE BINARY.
       01 GU.
          05 GU-A PIC X VALUE "a".
          05 GU-N PIC S9(4) USAGE COMPUTATIONAL VALUE -1234.
          05 GU-Z PIC X VALUE "z".
       01 GC.
          05 GC-A PIC X VALUE "a".
          05 GC-N PIC S9(4) USAGE COMP VALUE -1234.
          05 GC-Z PIC X VALUE "z".
       01 GB.
          05 GB-A PIC X VALUE "a".
          05 GB-N PIC S9(4) USAGE BINARY VALUE -1234.
          05 GB-Z PIC X VALUE "z".
       01 XU PIC X(4).
       01 XC PIC X(4).
       01 XB PIC X(4).
       01 IDF PIC X(3).
       01 HDF PIC X(3).
       01 SEF PIC X(3).
       01 KPF PIC X(3).
       01 RNG PIC S9(4) USAGE COMPUTATIONAL.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "W=" FUNCTION BYTE-LENGTH(CU)
               " " FUNCTION BYTE-LENGTH(CA)
               " " FUNCTION BYTE-LENGTH(BN)
           MOVE GU TO XU
           MOVE GC TO XC
           MOVE GB TO XB
           DISPLAY "BE=" FUNCTION ORD(XU(2:1))
               " " FUNCTION ORD(XU(3:1))
           MOVE "NO" TO IDF
           IF XU = XC AND XU = XB
               MOVE "YES" TO IDF
           END-IF
           DISPLAY "IDENT=" IDF
           MOVE 9999 TO RNG
           MOVE "NO" TO HDF
           IF RNG = 9999
               MOVE "YES" TO HDF
           END-IF
           DISPLAY "HOLD=" HDF
           MOVE "NO" TO SEF
           COMPUTE RNG = 9999 + 1
               ON SIZE ERROR MOVE "YES" TO SEF
           END-COMPUTE
           DISPLAY "SIZE=" SEF
           MOVE "NO" TO KPF
           IF RNG = 9999
               MOVE "YES" TO KPF
           END-IF
           DISPLAY "KEEP=" KPF
           GOBACK.
END PROGRAM L1UCMP01.
*>--- test
*> id: pb546_group_into_national_dynamic
*> rules: [GR-13.18.60.4-8]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB546 / design D-N8 - a GROUP sender into a national DYNAMIC LENGTH
      *> receiver. ISO 14.9.25.4 GR4: the move is alphanumeric to alphanumeric with
      *> no conversion, so DN's new STORAGE is G3's bytes; 8.5.1.10.4: the new length
      *> is the content's. Three bytes cannot be whole national content, so the last
      *> position is completed with the alphanumeric space (the fill the fixed
      *> national receiver FN takes): DN is two positions, LENGTH and BYTE-LENGTH 4
      *> (15.50.4 r6 and 15.14.4 r1 count bytes). Moved back into a 4-byte group
      *> (GR4 again) the bytes are ABC and a space; four bytes are two positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB546D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G3.
          05 G3A PIC X(3) VALUE "ABC".
       01 G4.
          05 G4A PIC X(4) VALUE "WXYZ".
       01 GX.
          05 GXA PIC X(4).
       01 DN PIC N DYNAMIC LENGTH.
       01 FN PIC N(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE G3 TO DN
           DISPLAY "LENGTH-DN=" FUNCTION LENGTH(DN)
           DISPLAY "BYTE-LENGTH-DN=" FUNCTION BYTE-LENGTH(DN)
           MOVE DN TO GX
           DISPLAY "GX=[" GX "]"
           MOVE G4 TO DN
           DISPLAY "LENGTH-DN=" FUNCTION LENGTH(DN)
           MOVE DN TO GX
           DISPLAY "GX=[" GX "]"
           MOVE G3 TO FN
           MOVE FN TO GX
           DISPLAY "FN-GX=[" GX "]"
           GOBACK.
END PROGRAM PB546D.
