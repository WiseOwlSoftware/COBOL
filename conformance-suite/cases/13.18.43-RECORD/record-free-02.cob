*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3253-record-contains-bits-beside-dynamic-one-over
*> rules: [SR-13.18.43.3-3]
*> portable: unverified
*>---
      *> kb/Work PB3253 - the BOUNDARY of ISO 1989 §2023:13.18.43.3 SR3 ("No record description entry for the file may
      *> specify a number of bytes greater than integer-1") for a record of USAGE BIT items beside a DYNAMIC LENGTH
      *> item: the two 3-bit items share ONE byte (§2023:8.5.1.6.3, GR4 of §2023:13.18.43.4) and D takes at most its LIMIT 10,
      *> so the description is 1 + 10 = 11 bytes at its greatest - ONE over integer-1 = 10, and the entry is refused;
      *> the same entry under RECORD CONTAINS 11 is the positive golden
      *> conformance-suite/cases/13.18.43-RECORD/pb3253_record_contains_bits_beside_dynamic.cob. WHY IT CAN FAIL: a
      *> maximum that gave each bit item a byte of its own (12) would refuse this as well, so only the pair pins 11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3253N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb3253n1.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 10 CHARACTERS.
       01  R.
           05 B1 PIC 1(3) USAGE BIT.
           05 B2 PIC 1(3) USAGE BIT.
           05 D  PIC X DYNAMIC LENGTH LIMIT 10.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F.
           CLOSE F.
           STOP RUN.
*>--- test
*> id: pb721-record-contains-larger-record
*> rules: [SR-13.18.43.3-3]
*> portable: unverified
*>---
*> ISO 13.18.43.3 SR3, the FORMAT 1 (fixed-length) rule: "No record description
*> entry for the file may specify a number of bytes greater than integer-1."
*> F-REC describes 20 bytes and the clause states integer-1 = 10, so the entry is
*> not conforming source. The size compared is 13.18.43.4 GR3's - "the sum of the
*> number of bytes in all fixed length elementary items plus the sum of the maximum
*> number of bytes in any occurs-depending table subordinate to the record".
*> Until kb/Work PB721 nothing screened this rule and the program compiled clean.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB721SR3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb721sr3.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 10.
01 F-REC PIC X(20).
WORKING-STORAGE SECTION.
01 WS-LEN PIC 9(4) VALUE 0.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F
    CLOSE F
    STOP RUN.
*>--- test
*> id: pb3253_record_contains_bits_beside_dynamic
*> rules: [SR-13.18.43.3-3, GR-13.18.43.4-8, GR-13.18.43.4-4]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB3253 - ISO 1989 §2023:13.18.43.3 SR3 ("No record description entry for the file may specify a number of
      *> bytes greater than integer-1") over a record that holds USAGE BIT items BESIDE a DYNAMIC LENGTH item.
      *> §2023:13.18.43.4 GR8b sizes the record description at its MAXIMUM ("The maximum number of table elements
      *> described in the record is used in the summation above to determine the maximum number of bytes associated
      *> with the record description"), a dynamic-length item counting at its maximum size, the smallest of its LIMIT,
      *> its prefixed usage's largest integer and the implementor's maximum (§2023:8.5.1.10.1), and GR4 counts a trailing
      *> partial byte whole ("the record size includes the entire byte in which that data item ends").
      *>
      *> DERIVATION: B1 and B2 are same-level USAGE BIT items of 3 bits each, so §2023:8.5.1.6.3 places B2 in the byte B1
      *> starts - the bits take ONE byte, not two - and D takes at most its LIMIT 10: the description is 1 + 10 = 11
      *> bytes at its greatest, EXACTLY integer-1 of RECORD CONTAINS 11, so the entry is LEGAL. The negative
      *> conformance-suite/cases/13.18.43-RECORD/pb3253-record-contains-bits-beside-dynamic-one-over.cob states 10.
      *> Before kb/Work PB3253 the maximum re-summed each bit item as a byte of its own, 12, and this legal entry was
      *> refused (COBOL2010) - while the minimum, 1, already shared the byte.
      *>
      *> WHY EACH LEG CAN FAIL: a Format 1 file is plain 11-byte blocks (D-FRA (vi)), each member at the position it
      *> has at its maximum size; the members are overwritten with junk before every READ, so a value that is right
      *> can only have come from the file. R1 fills the bits and D; R2 has D empty (the minimum, 1 byte) and the
      *> bits at the other extreme, so a bit run that was not read back at the byte it was written in shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3253BD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb3253bd.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 11 CHARACTERS.
       01  R.
           05 B1 PIC 1(3) USAGE BIT.
           05 B2 PIC 1(3) USAGE BIT.
           05 D  PIC X DYNAMIC LENGTH LIMIT 10.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE B"101" TO B1.
           MOVE B"011" TO B2.
           MOVE "HELLO" TO D.
           WRITE R.
           DISPLAY "W1 " FS.
           MOVE B"000" TO B1.
           MOVE B"110" TO B2.
           MOVE "" TO D.
           WRITE R.
           DISPLAY "W2 " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE B"111" TO B1.
           MOVE B"111" TO B2.
           MOVE "JUNKJUNKJU" TO D.
           READ F.
           DISPLAY "R1 " B1 " " B2 " D=[" D "] " FS.
           MOVE B"111" TO B1.
           MOVE B"111" TO B2.
           MOVE "JUNKJUNKJU" TO D.
           READ F.
           DISPLAY "R2 " B1 " " B2 " D=[" D "] " FS.
           CLOSE F.
           GOBACK.
END PROGRAM PB3253BD.
*>--- test
*> id: pb1562-record-varying-range-below-dynamic-minimum
*> rules: [SR-13.18.43.3-4]
*> portable: unverified
*>---
*> kb/Work PB1562 (the lower arm) - ISO 1989 §2023:13.18.43.3 SR4: record descriptions "shall describe neither records that
*> contain a lesser number of bytes than that specified by integer-2". A record description's smallest size is GR8 a)'s
*> sum with every variable member at its minimum, and a dynamic-length item may be zero length (§2023:8.5.4 GR4: "A
*> data item defined with the DYNAMIC LENGTH clause that is a zero-length item" - a data item "whose minimum length
*> is zero") - so the record below can contain 3 bytes, fewer than integer-2 = 5. The screen used to skip every
*> record holding a dynamic-length item.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1562LO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb1562lo.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 5 TO 50 CHARACTERS.
01 R.
   05 KY PIC X(3).
   05 C  PIC X DYNAMIC LENGTH LIMIT 20.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F
    CLOSE F
    STOP RUN.
*>--- test
*> id: pb1562-record-varying-range-unbounded-dynamic
*> rules: [SR-13.18.43.3-4]
*> portable: unverified
*>---
*> kb/Work PB1562 (the sibling arm) - ISO 1989 §2023:13.18.43.3 SR4: record descriptions "shall describe neither records
*> that contain a lesser number of bytes than that specified by integer-2 nor records that contain a greater number of
*> bytes than that specified by integer-3". The upper arm compares GR8 b)'s maximum, which for a dynamic-length item
*> is its LIMIT or, with none, the implementor maximum (§2023:8.5.1.10.1; DOC-A.1-62) - so the unbounded member below
*> describes records far above integer-3 = 100. The screen used to skip every record holding a dynamic-length item,
*> for this Format 2 clause as for Format 1's SR3 (pb1562-record-contains-unbounded-dynamic).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1562UV.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb1562uv.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 3 TO 100 CHARACTERS.
01 R.
   05 KY PIC X(3).
   05 C  PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F
    CLOSE F
    STOP RUN.
*>--- test
*> id: pb5810-record-depending-table-element-relative
*> rules: [SR-13.18.43.3-6]
*> portable: unverified
*>---
*> kb/Work PB5810 - as pb5810-record-depending-table-element-indexed, for a relative file: its RECORD clause is the sequential
*> one (§1985:VIII.3.2.4 GR5), and TL, subject to an OCCURS clause, is a table element named without a subscript
*> (§2023:8.4.2.3.3 SR5: "Each table element reference shall be subscripted").
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5810RL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RL ASSIGN TO "pb5810rl.rel"
        ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD RL RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS DEPENDING ON TL.
01 RL-R PIC X(8).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 G.
   05 TL PIC 99 OCCURS 2.
PROCEDURE DIVISION.
P.
    OPEN OUTPUT RL
    MOVE 9 TO TL (1)
    WRITE RL-R INVALID KEY DISPLAY "IK" END-WRITE
    STOP RUN.
*>--- test
*> id: pb5810-record-depending-table-element-sort
*> rules: [SR-13.18.43.3-6]
*> portable: unverified
*>---
*> kb/Work PB5810 - as pb5810-record-depending-table-element-indexed, for a sort-merge file description: its RECORD clause is
*> the sequential one (§1985:XI.3.2.4 GR2), and TL, subject to an OCCURS clause, is a table element named without a subscript
*> (§2023:8.4.2.3.3 SR5: "Each table element reference shall be subscripted").
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5810SD.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "pb5810sd.tmp".
DATA DIVISION.
FILE SECTION.
SD SF RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS DEPENDING ON TL.
01 SF-R.
   05 SF-K PIC X(2).
   05 SF-D PIC X(6).
WORKING-STORAGE SECTION.
01 G.
   05 TL PIC 99 OCCURS 2.
PROCEDURE DIVISION.
M SECTION.
P.
    SORT SF ON ASCENDING KEY SF-K INPUT PROCEDURE IS IP OUTPUT PROCEDURE IS OP.
    STOP RUN.
IP SECTION.
IP1.
    MOVE "ABCDEFGH" TO SF-R
    MOVE 3 TO TL (1)
    RELEASE SF-R.
OP SECTION.
OP1.
    RETURN SF AT END DISPLAY "AE".
*>--- test
*> id: pb858-record-depending-in-record
*> rules: [SR-13.18.43.3-6]
*> portable: unverified
*>---
      *> RECORD ... DEPENDING ON AN ITEM OF THE FD'S OWN RECORD (kb/Work PB858).
      *> ISO/IEC 1989:2023 §2023:13.18.43.3 SR6: "Data-name-1 shall describe an elementary
      *> unsigned integer in the working-storage, local-storage, or linkage section."
      *> F-LEN is an elementary unsigned integer, but it is described in the FILE
      *> section (inside F-REC), so the third obligation is broken. The rule is in every
      *> edition (Annex E lists no change to the RECORD clause). Refused, COBOL2922.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB858DR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb858dr.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 20
           DEPENDING ON F-LEN.
       01 F-REC.
          05 F-LEN PIC 9(2).
          05 F-DATA PIC X(18).
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
*>--- test
*> id: pb858-record-depending-not-unsigned-integer
*> rules: [SR-13.18.43.3-6]
*> portable: unverified
*>---
      *> RECORD ... DEPENDING ON A GROUP, A SIGNED ITEM AND A NON-INTEGER (kb/Work PB858).
      *> ISO/IEC 1989:2023 §2023:13.18.43.3 SR6: "Data-name-1 shall describe an elementary
      *> unsigned integer in the working-storage, local-storage, or linkage section."
      *> Each item is in working-storage, so only the first two obligations are asked:
      *> W-GRP is a group (not elementary), W-SGN is signed, W-DEC has a decimal place.
      *> Each is refused, COBOL2922.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB858DU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb858du1.dat".
           SELECT G ASSIGN TO "pb858du2.dat".
           SELECT H ASSIGN TO "pb858du3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 20
           DEPENDING ON W-GRP.
       01 F-REC PIC X(20).
       FD G RECORD IS VARYING IN SIZE FROM 1 TO 20
           DEPENDING ON W-SGN.
       01 G-REC PIC X(20).
       FD H RECORD IS VARYING IN SIZE FROM 1 TO 20
           DEPENDING ON W-DEC.
       01 H-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 W-GRP.
          05 W-A PIC 99.
       01 W-SGN PIC S99.
       01 W-DEC PIC 9V9.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
*>--- test
*> id: pb5810-record-depending-table-element-indexed
*> rules: [SR-13.18.43.3-6, FMT-13.18.43.2, FMT-13.4.6.2, SR-13.4.5.3-5, SR-13.4.5.3-7]
*> portable: unverified
*>---
*> kb/Work PB5810 - §2023:13.18.43.2 Format 2 prints "DEPENDING ON data-name-1", a bare data-name, and
*> §2023:8.4.2.3.3 SR5 requires "Each table element reference shall be subscripted" outside seven contexts, none of which is
*> the RECORD clause. TL is an item subject to an OCCURS clause, so naming it here without a subscript is a table element
*> reference with no subscript. The clause is the same for an indexed file (§1985:IX.3.2.4 GR5). The program used to
*> compile at every edition and its WRITE ignored the length register (status 00 where an elementary item gives 44).
*> The accepted sibling is pb5810_record_depending_elementary_relative.cob.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5810IX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT XF ASSIGN TO "pb5810ix.dat"
        ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
        RECORD KEY IS XF-K FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD XF RECORD IS VARYING IN SIZE FROM 4 TO 12 CHARACTERS DEPENDING ON TL.
01 XF-R.
   05 XF-K PIC X(4).
   05 XF-D PIC X(8).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 G.
   05 TL PIC 99 OCCURS 2.
PROCEDURE DIVISION.
P.
    OPEN OUTPUT XF
    MOVE 13 TO TL (1)
    WRITE XF-R INVALID KEY DISPLAY "IK" END-WRITE
    STOP RUN.
*>--- test
*> id: pb721-record-varying-negative-minimum
*> rules: [SR-13.18.43.3-7]
*> portable: unverified
*>---
*> ISO 13.18.43.3 SR7: "Integer-2 shall be greater than or equal to zero."
*> !! THE RULE HAS TWO HALVES AND THIS IS THE REJECTING ONE. The PERMITTING half -
*> that FROM 0 is legal and shall compile - is witnessed by
*> conformance-suite/cases/8.5.4-Zero-length-items/pb721_zero_length_record.cob and its COBOL-85 twin; a
*> corpus that pinned only the permission would never notice a compiler that
*> accepted a negative minimum too.
*> A negative operand cannot be written at all, and that is the GENERAL FORMAT's
*> doing rather than a screen's: 5.5 rule 1 - "When the term 'integer-n' (n = 1, 2,
*> ...) is used in a general format and associated rules, it refers to a fixed-point
*> integer literal that shall be unsigned and nonzero unless otherwise specified in
*> the associated rules" - makes every integer-n UNSIGNED, so the minus sign is
*> refused where the format writes integer-2. (SR7 is precisely the "unless
*> otherwise specified" override, and it overrides the NONZERO half only.)
*> kb/Work PB721.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB721SR7NEG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb721sr7neg.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM -1 TO 20 DEPENDING ON WS-LEN.
01 F-REC PIC X(20).
WORKING-STORAGE SECTION.
01 WS-LEN PIC 9(4) VALUE 0.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F
    CLOSE F
    STOP RUN.
*>--- test
*> id: pb721-record-contains-negative-minimum
*> rules: [SR-13.18.43.3-8]
*> portable: unverified
*>---
*> ISO 13.18.43.3 SR8: "Integer-4 shall be greater than or equal to zero" - SR7's
*> twin over the Format 3 clause, and the same two halves. The permitting half is
*> the zero-length-record goldens; this is the rejecting one.
*> Same mechanism, same citation: 5.5 rule 1 makes integer-4 an unsigned literal, so
*> RECORD CONTAINS -1 TO 20 is refused where the format writes it (COBOL7737, the
*> one integer-n screen, kb/Work PB6021). The pair exists
*> because a screen written for Format 2 alone is the shape that ships one arm of a
*> two-format rule (the repository's most reproducible defect). kb/Work PB721.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB721SR8NEG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb721sr8neg.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS -1 TO 20.
01 F-REC PIC X(20).
WORKING-STORAGE SECTION.
01 WS-LEN PIC 9(4) VALUE 0.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F
    CLOSE F
    STOP RUN.
