      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-III_2-T7_10
      *> rules: [1985-GR-III.2-T7.10, 1985-GR-III.2-T7.11, 1985-GR-III.2-T7.12, 1985-GR-III.2-T7.13, 1985-GR-III.2-T7.14, 1985-GR-III.2-T7.15, 1985-GR-III.2-T7.6, 1985-GR-III.2-T7.8, 1985-GR-III.2-T7.9]
      *> accept: [85]
      *>---
      *> §1985:III.2 Table 7 row 10; §1985:III.2 Table 7 row 11;
      *> §1985:III.2 Table 7 row 12; §1985:III.2 Table 7 row 13;
      *> §1985:III.2 Table 7 row 14; §1985:III.2 Table 7 row 15;
      *> §1985:III.2 Table 7 row 6; §1985:III.2 Table 7 row 8;
      *> §1985:III.2 Table 7 row 9 ((section preamble)). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPECCHAR.
      * 1985 III.2 Table 7 rows 6-15: each special character in use.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-AMT        PIC 9(4)V99 VALUE 1234.5.
       01  W-CUR        PIC $$,$$9.99.
       01  W-DEC        PIC 9.99.
       01  W-TAB.
           05  W-EL     PIC 9 OCCURS 3 TIMES.
       01  W-STR        PIC X(6) VALUE "AB""CDE".
       01  W-N          PIC 99 VALUE 0.
       01  W-OK         PIC 99 VALUE 0.
       01  W-N-E PIC Z9.
       01  W-OK-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE W-AMT TO W-CUR; MOVE 1.5 TO W-DEC.
           IF W-CUR = "$1,234.50"  ADD 1 TO W-OK.
           IF W-DEC = "1.50" ADD 1 TO W-OK.
           MOVE 7 TO W-EL (2).
           COMPUTE W-N = (W-EL (2) + 1) * 2.
           IF W-N = 16 ADD 1 TO W-OK.
           IF W-N > 15 ADD 1 TO W-OK.
           IF W-N < 17 ADD 1 TO W-OK.
           IF W-STR (3:1) = """" ADD 1 TO W-OK.
           IF W-STR (4:3) = "CDE" ADD 1 TO W-OK.
           MOVE W-N TO W-N-E
           DISPLAY "CUR=" W-CUR " DEC=" W-DEC " N=" W-N-E.
           IF W-OK = 7
           DISPLAY "SPECCHAR PASS"
               ELSE
               MOVE W-OK TO W-OK-E
               DISPLAY "SPECCHAR FAIL " W-OK-E.
           EXIT PROGRAM.
       END PROGRAM SPECCHAR.
      *>--- test
      *> id: 1985-GR-III_2-T7_7
      *> rules: [1985-GR-III.2-T7.7]
      *> accept: [85]
      *>---
      *> §1985:III.2 Table 7 row 7 ((section preamble)). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECCOMMA.
      * 1985 III.2 Table 7 rows 7, 9: comma as decimal point,
      * period as insertion character under DECIMAL-POINT IS COMMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-AMT        PIC 9(4)V99 VALUE 1234,5.
       01  W-ED         PIC Z.ZZ9,99.
       PROCEDURE DIVISION.
       P1.
           MOVE W-AMT TO W-ED.
           DISPLAY "ED=" W-ED.
           IF W-ED = "1.234,50" DISPLAY "DECCOMMA PASS"
               ELSE DISPLAY "DECCOMMA FAIL".
           EXIT PROGRAM.
       END PROGRAM DECCOMMA.
      *>--- test
      *> id: 1985-GR-III_2-p100
      *> rules: [1985-GR-III.2-p100, 1985-GR-III.2-p110]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The run unit's status reading
      *> (wiseowl/status-reads/85.json) is `continues`: the program
      *> goes on past a critical I-O status (39 on opnfat85.dat), and
      *> its expected lines hold only where the run unit does. "Certain
      *> classes of I-O status values indicate critical error
      *> conditions" and "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:VII.1.3.5; §1985:C.2 item 43), so
      *> no portable program observes those lines. The test stays out
      *> of the portable suite and WiseOwl alone runs it.
      *> §1985:III.2 p100; §1985:III.2 p110 ((section preamble)). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *>--- conformance-case
      *> id: open_fixed_attribute_conflict
      *> rules: [GR-9.1.13.6-7, GR-12.4.5.10.3-1, GR-14.9.27.4-10,
      *>    DOC-A.1-129]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNFAT85.
      *> ISO/IEC 1989:2023 §2023:14.9.27.4 GR10 — the OPEN statement's fixed
      *> file attribute comparison, and the Annex A.1 item 129 validated
      *> set it delegates to the implementor (kb/Work PB193).
      *>
      *> GR10: "During the execution of the OPEN statement when the file
      *> connector is matched with the file and the file exists, the
      *> attributes of the file connector as specified in the file
      *> control paragraph and the file description entry are compared
      *> with the fixed file attributes of the file. If the attributes
      *> don't match, a file attribute conflict condition occurs, the
      *> execution of the OPEN statement is unsuccessful, and the I-O
      *> status associated with file-name-1 is set to '39'." It then
      *> delegates: "The implementor defines which of the fixed-file
      *> attributes are validated during the execution of the OPEN
      *> statement. The validation of fixed-file attributes may vary
      *> depending on the organization or storage medium of the file."
      *>
      *> WiseOwl COBOL's determination USES that permission, and this golden
      *> pins BOTH of its arms:
      *>
      *>   PART A (steps 1-9), a RELATIVE subject. A relative store is
      *>   an implementor-defined structure whose layout IS the record
      *>   type and the record sizes, so those are validated along with
      *>   the organization — §2023:9.1.6's "primary attribute", of which
      *>   §2023:9.1.6 names exactly three: "There are three organizations:
      *>   sequential, relative, and indexed". The indexed key
      *>   attributes are the 2023 twin, ..._conflict_ix.
      *>
      *>   PART B (steps 10-13), a FIXED-LENGTH SEQUENTIAL subject.
      *>   Such a file is PLAIN BYTES and records NOTHING, so nothing
      *>   about it is validated: §2023:9.1.7.2 puts its record lengths
      *>   in the data and in the reading program rather than in the
      *>   file — "In record sequential files the length of each
      *>   record is determined by any information the implementor may
      *>   add to the record on the physical storage medium (such as
      *>   record length headers)", and WiseOwl COBOL adds none to a
      *>   fixed-length record sequential file — and the standard
      *>   answers the resulting disagreement with a SUCCESSFUL
      *>   completion: §2023:9.1.13.2 GR3, "I-O status = 04. A READ
      *>   statement is successfully executed but the physical record
      *>   from the file is shorter than or longer than the minimum or
      *>   maximum length of records allowed for the fixed file
      *>   attributes for that file." Step 12 shows that '04' happening
      *>   where a '39' at step 11 would have made it unreachable.
      *>   Step 13 shows the direction the FORMAT CAN see: a plain byte
      *>   stream carries no store header, so a RELATIVE description
      *>   cannot interpret it at all.
      *>
      *>   PART C (steps 14-16), a RECORD VARYING SEQUENTIAL subject.
      *>   §2023:9.1.7.2's "such as record length headers" is exactly what
      *>   WiseOwl COBOL adds to a VARYING record-sequential file — a
      *>   4-byte little-endian length prefix per record, by the method
      *>   §2023:12.4.5.11.4 GR5 leaves to the implementor ("If the RECORD
      *>   DELIMITER clause is not specified, the method used for
      *>   determining the length of a variable-length record is
      *>   specified by the implementor") — so that prefix is the one
      *>   §2023:9.1.6 attribute a sequential file DOES record, and the
      *>   whole of what GR10 compares for one.
      *>
      *> The rule is version-invariant (inventory row GR-14.9.27.4-10:
      *> 85, 2002, 2014, 2023), so it is pinned at the OLDEST edition
      *> here and at the newest by the indexed twin.
      *>
      *> STEP 6 pins the other half of the determination: §2023:14.9.27.4
      *> GR18 — "If the OUTPUT phrase is specified, the successful
      *> execution of the OPEN statement creates the file" — makes an
      *> OPEN OUTPUT a CREATION, and §2023:9.1.6 fixes a file's attributes
      *> "at the time it is created". So OPEN OUTPUT is never judged
      *> against the previous file's attributes; it ESTABLISHES them,
      *> and steps 7 and 8 show the roles of the two FDs swapped.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> PART A's subject: a RELATIVE file of fixed 20-byte records.
           SELECT F-MAKE ASSIGN TO "opnfat85.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS MK-ST.
      *> Same organization and record type, DIFFERENT record size.
           SELECT F-BIG ASSIGN TO "opnfat85.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS BG-ST.
      *> Different ORGANIZATION, same record size.
           SELECT F-SEQ ASSIGN TO "opnfat85.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SQ-ST.
      *> The MATCHING connector — every validated attribute agrees.
           SELECT F-SAME ASSIGN TO "opnfat85.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SM-ST.
      *> Same organization and maximum size, different RECORD TYPE.
           SELECT F-VAR ASSIGN TO "opnfat85.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS VR-ST.
      *> PART B's subject: a SEQUENTIAL file of fixed 20-byte records.
           SELECT G-MAKE ASSIGN TO "opnfat85b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GM-ST.
      *> Same organization, WIDER record — not a conflict.
           SELECT G-WIDE ASSIGN TO "opnfat85b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GW-ST.
      *> Different ORGANIZATION over the sequential file — a conflict.
           SELECT G-REL ASSIGN TO "opnfat85b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS GR-ST.
      *> PART C. A RECORD VARYING description over PART B's plain
      *> 40-byte file, whose bytes are not a record-length framing.
           SELECT G-VARY ASSIGN TO "opnfat85b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GV-ST.
      *> PART C's own subject: a varying file WiseOwl COBOL writes.
           SELECT H-VARY ASSIGN TO "opnfat85c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS HV-ST.
      *> The same file through a WIDER minimum — the '04' boundary.
           SELECT J-VARY ASSIGN TO "opnfat85c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS JV-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-MAKE.
       01 MK-REC PIC X(20).
       FD F-BIG.
       01 BG-REC PIC X(40).
       FD F-SEQ.
       01 SQ-REC PIC X(20).
       FD F-SAME.
       01 SM-REC PIC X(20).
       FD F-VAR
           RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
               DEPENDING ON VR-LEN.
       01 VR-REC PIC X(40).
       FD G-MAKE.
       01 GM-REC PIC X(20).
       FD G-WIDE.
       01 GW-REC PIC X(30).
       FD G-REL.
       01 GR-REC PIC X(20).
       FD G-VARY
           RECORD IS VARYING IN SIZE FROM 5 TO 40 CHARACTERS
               DEPENDING ON GV-LEN.
       01 GV-REC PIC X(40).
       FD H-VARY
           RECORD IS VARYING IN SIZE FROM 5 TO 40 CHARACTERS
               DEPENDING ON HV-LEN.
       01 HV-REC PIC X(40).
       FD J-VARY
           RECORD IS VARYING IN SIZE FROM 30 TO 40 CHARACTERS
               DEPENDING ON JV-LEN.
       01 JV-REC PIC X(40).
       WORKING-STORAGE SECTION.
       01 MK-ST PIC XX.
       01 BG-ST PIC XX.
       01 SQ-ST PIC XX.
       01 SM-ST PIC XX.
       01 VR-ST PIC XX.
       01 VR-LEN PIC 9(4).
       01 GM-ST PIC XX.
       01 GW-ST PIC XX.
       01 GR-ST PIC XX.
       01 GV-ST PIC XX.
       01 GV-LEN PIC 9(4).
       01 HV-ST PIC XX.
       01 HV-LEN PIC 9(4).
       01 JV-ST PIC XX.
       01 JV-LEN PIC 9(4).
       01  HV-LEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
      *> 1. Create PART A's subject. GR18: the OPEN OUTPUT creates the
      *>    file, so §2023:9.1.6 fixes its attributes here — RELATIVE, fixed
      *>    record type, minimum and maximum logical record size 20.
           OPEN OUTPUT F-MAKE
           MOVE "ALPHA" TO MK-REC
           WRITE MK-REC INVALID KEY CONTINUE END-WRITE
           MOVE "BRAVO" TO MK-REC
           WRITE MK-REC INVALID KEY CONTINUE END-WRITE
           CLOSE F-MAKE
           DISPLAY "S1-MAKE=" MK-ST
      *> 2. Record size 40 against a RELATIVE file created with 20 —
      *>    §2023:9.1.6's "minimum and maximum logical record size in bytes"
      *>    are validated for a relative store, whose slot layout IS
      *>    those sizes, so GR10's comparison fails: '39' (§2023:9.1.13.6
      *>    item 7).
           OPEN INPUT F-BIG
           DISPLAY "S2-BIGGER=" BG-ST
      *> 3. ORGANIZATION SEQUENTIAL against a RELATIVE file, and it is
      *>    NOT a conflict: '00'. — THIS IS WHAT OWNER DECISION
      *>    2026-09-07 GIVES UP (kb/Work PB802: "Let's match GNUCobol's
      *>    implementation in spirit. No sidecar of any type."), and it
      *>    is pinned so that it stays a DECISION rather than becoming
      *>    a regression nobody noticed. GR10 compares the connector
      *>    with "the fixed file attributes of the file", and a
      *>    fixed-length record sequential file is plain bytes that
      *>    record none — so nothing in this file contradicts this
      *>    description. The catalog sidecar that used to answer '39'
      *>    here was a second artifact beside the data file; with it
      *>    gone, what survives is step 13's REVERSE direction (a plain
      *>    file opened through a RELATIVE FD has no store header and
      *>    is still '39') and RecordLayoutNotice's stderr report that
      *>    the byte count is not a whole multiple of 20.
           OPEN INPUT F-SEQ
           DISPLAY "S3-SEQUENTIAL=" SQ-ST
      *>    What the successful OPEN then admits is the STORE'S OWN
      *>    BYTES read as 20-character records — the misread this
      *>    rule used to prevent, and the one RecordLayoutNotice
      *>    reports on stderr above. ⛔ The CLOSE is load-bearing: an
      *>    OPEN that was unsuccessful left NO connector open, so
      *>    step 6's OPEN OUTPUT on this same physical file would
      *>    otherwise meet a §2023:9.1.15 sharing conflict ('61') instead
      *>    of GR18's creation.
           READ F-SEQ
               AT END DISPLAY "S3-UNEXPECTED-AT-END"
           END-READ
           DISPLAY "S3B-SEQ-READ=" SQ-ST
           CLOSE F-SEQ
      *> 4. Every validated attribute agrees: the OPEN succeeds ('00')
      *>    and the file reads normally. Without this direction the
      *>    check could pass by rejecting everything.
           OPEN INPUT F-SAME
           DISPLAY "S4-MATCH=" SM-ST
           READ F-SAME
               AT END DISPLAY "S4-UNEXPECTED-AT-END"
           END-READ
           DISPLAY "R1=[" SM-REC "]"
           CLOSE F-SAME
      *> 5. GR10 is not INPUT-only: it fires whenever the file exists,
      *>    and an EXTEND that appends 40-byte records to a 20-byte
      *>    relative store would corrupt it permanently.
           OPEN EXTEND F-BIG
           DISPLAY "S5-EXTEND=" BG-ST
      *> 6. GR18: OPEN OUTPUT CREATES the file, so it is not judged
      *>    against the old attributes — it establishes new ones.
           OPEN OUTPUT F-BIG
           DISPLAY "S6-OUTPUT-40=" BG-ST
           MOVE "CHARLIE" TO BG-REC
           WRITE BG-REC INVALID KEY CONTINUE END-WRITE
           CLOSE F-BIG
      *> 7. The file's fixed attributes are now the 40-byte ones, so
      *>    the connector that matched in step 4 conflicts.
           OPEN INPUT F-SAME
           DISPLAY "S7-OLD-20=" SM-ST
      *> 8. ... and the connector that conflicted in step 2 matches.
           OPEN INPUT F-BIG
           DISPLAY "S8-NEW-40=" BG-ST
           READ F-BIG
               AT END DISPLAY "S8-UNEXPECTED-AT-END"
           END-READ
           DISPLAY "R2=[" BG-REC "]"
           CLOSE F-BIG
      *> 9. §2023:9.1.6's "record type (fixed or variable)": a RECORD IS
      *>    VARYING connector over a relative file created with
      *>    fixed-length records conflicts even though its MAXIMUM
      *>    size agrees — the record type and the minimum do not.
           OPEN INPUT F-VAR
           DISPLAY "S9-VARYING=" VR-ST
      *> 10. PART B. Create the SEQUENTIAL subject the same way: two
      *>     fixed 20-byte records, a 40-byte plain byte stream with
      *>     no length information of WiseOwl COBOL's on it at all.
           OPEN OUTPUT G-MAKE
           MOVE "ABCDEFGHIJKLMNOPQRST" TO GM-REC
           WRITE GM-REC
           MOVE "UVWXYZ0123456789----" TO GM-REC
           WRITE GM-REC
           CLOSE G-MAKE
           DISPLAY "S10-MAKE-SEQ=" GM-ST
      *> 11. THE DETERMINATION. A 30-byte record description over a
      *>     sequential file created with 20-byte records is NOT a
      *>     file attribute conflict: '00'. §2023:9.1.7.2 makes the record
      *>     length a property of the reading program here, and the
      *>     standard's answer to the disagreement is step 12's '04',
      *>     which a '39' at this step would make unreachable.
           OPEN INPUT G-WIDE
           DISPLAY "S11-SEQ-WIDER=" GW-ST
      *> 12. §2023:9.1.13.2 GR3. The file holds 40 bytes; read through a
      *>     30-byte description that is one full 30-byte record
      *>     ('00', the length equals the maximum) and then a 10-byte
      *>     remainder, which is SHORTER than the minimum — '04', a
      *>     SUCCESSFUL completion, the record still delivered and
      *>     right-space-filled into the 30-byte record area.
           READ G-WIDE
               AT END DISPLAY "S12A-UNEXPECTED-AT-END"
           END-READ
           DISPLAY "S12A=" GW-ST " [" GW-REC "]"
           READ G-WIDE
               AT END DISPLAY "S12B-UNEXPECTED-AT-END"
           END-READ
           DISPLAY "S12B=" GW-ST " [" GW-REC "]"
           READ G-WIDE
               AT END DISPLAY "S12C=EOF"
           END-READ
           CLOSE G-WIDE
      *> 13. The direction the FORMAT records: a RELATIVE description
      *>     over a plain byte stream finds no store header, so it
      *>     cannot interpret the file at all — '39'.
           OPEN INPUT G-REL
           DISPLAY "S13-SEQ-AS-RELATIVE=" GR-ST
      *> 14. PART C. A RECORD VARYING description over PART B's plain
      *>     40-byte file. Its first four bytes are the DATA "ABCD",
      *>     which as a little-endian length prefix name 1,145,258,561
      *>     bytes the 40-byte file does not hold — so the file is not
      *>     framed, the connector's declared VARIABLE record type
      *>     contradicts the medium, and GR10's comparison fails: '39'
      *>     (§2023:9.1.13.6 GR7).
           OPEN INPUT G-VARY
           DISPLAY "S14-VARY-FOREIGN=" GV-ST
      *> 15. The other direction, without which the check could pass by
      *>     refusing every varying file: a varying file WiseOwl COBOL
      *>     itself wrote parses, so the OPEN succeeds and the record
      *>     comes back at the length it was written (§2023:13.18.43.4 GR13,
      *>     reported by GR15 in the DEPENDING ON item).
           OPEN OUTPUT H-VARY
           MOVE 5 TO HV-LEN
           MOVE "HELLO" TO HV-REC
           WRITE HV-REC
           CLOSE H-VARY
           DISPLAY "S15-VARY-MAKE=" HV-ST
           OPEN INPUT H-VARY
           DISPLAY "S15-VARY-OPEN=" HV-ST
           READ H-VARY
               AT END DISPLAY "S15-UNEXPECTED-AT-END"
           END-READ
           MOVE HV-LEN TO HV-LEN-E
           DISPLAY "S15-VARY-READ=" HV-ST " LEN=" HV-LEN-E
           CLOSE H-VARY
      *> 16. THE BOUNDARY OF THE RULE. The same file through a
      *>     description whose MINIMUM is 30: the prefix still PARSES
      *>     (it names 5 bytes and the file holds them), so there is no
      *>     file attribute conflict and the OPEN succeeds. The
      *>     disagreement is the READ's, and the standard answers it
      *>     with §2023:9.1.13.2 GR3's '04' — a SUCCESSFUL completion
      *>     that a '39' at this OPEN would have made unreachable.
           OPEN INPUT J-VARY
           DISPLAY "S16-VARY-BOUNDS-OPEN=" JV-ST
           READ J-VARY
               AT END DISPLAY "S16-UNEXPECTED-AT-END"
           END-READ
           DISPLAY "S16-VARY-BOUNDS-READ=" JV-ST
           CLOSE J-VARY
           EXIT PROGRAM.
       END PROGRAM OPNFAT85.
      *>--- test
      *> id: 1985-GR-III_2-p108
      *> rules: [1985-GR-III.2-p108]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:III.2 p108 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPIAT.
      * FILE POSITION INDICATOR (1985 III.2 P108): AFTER AT END THE
      * FPI INDICATES "THE AT END CONDITION ALREADY EXISTS", SO A
      * SECOND READ GIVES STATUS 46; AN OPTIONAL INPUT FILE NOT
      * PRESENT GIVES AT END (STATUS 10) ON THE FIRST READ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FPIAT1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT OPTIONAL F2 ASSIGN TO "FPIATNOPE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       01  S4 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1 F2.
       D1P.
           EXIT.
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT F1.
           MOVE "AAAA" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           MOVE ST1 TO S1.
           READ F1.
           MOVE ST1 TO S2.
           READ F1.
           MOVE ST1 TO S3.
           CLOSE F1.
           OPEN INPUT F2.
           READ F2.
           MOVE ST2 TO S4.
           CLOSE F2.
           IF S1 = "00" AND S2 = "10" AND S3 = "46" AND S4 = "10"
               DISPLAY "PASS FPIAT " S1 " " S2 " " S3 " " S4
           ELSE
               DISPLAY "FAIL FPIAT " S1 " " S2 " " S3 " " S4.
           EXIT PROGRAM.
       END PROGRAM FPIAT.
      *>--- test
      *> id: 1985-GR-III_2-p108-use-85
      *> rules: [1985-GR-III.2-p108]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "A sequential READ statement is attempted
      *> for the first time on an optional input file that is not
      *> present"
      *> §1985:VII.1.3.5: "The preceding READ statement caused an at
      *> end condition"
      *> An optional absent file opens 05 and its first READ ends 10;
      *> a file read to its end answers 10 and the next READ 46, the
      *> critical status shown in the USE procedure.
      *> Sibling of the withdrawn 1985-GR-III_2-p108 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPIATU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FPIATU1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT OPTIONAL F2 ASSIGN TO "FPIATUNOPE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S4 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1 F2.
       D1P.
           IF ST1 = "46"
               DISPLAY "USE " ST1 " AFTER " S4 " " S1 " " S2
               EXIT PROGRAM
           END-IF.
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT F1.
           MOVE "AAAA" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F2.
           DISPLAY "OPEN OPTIONAL " ST2.
           READ F2.
           MOVE ST2 TO S4.
           CLOSE F2.
           OPEN INPUT F1.
           READ F1.
           MOVE ST1 TO S1.
           READ F1.
           MOVE ST1 TO S2.
           READ F1.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM FPIATU.
      *>--- test
      *> id: 1985-GR-III_2-p11
      *> rules: [1985-GR-III.2-p11]
      *> accept: [85]
      *>---
      *> §1985:III.2 p11 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p11: an arithmetic statement or expression gives
      * the mathematically correct result.
      * Expect: C1 +041.5 OK / C2 0.3 OK / C3 2.50 OK / C4 -12 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11AR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1  PIC S999V9 SIGN LEADING SEPARATE.
       01  R2  PIC 9V9.
       01  R3  PIC 9V99.
       01  R4  PIC S99 SIGN LEADING SEPARATE.
       01  R1-E PIC +999.9.
       01  R2-E PIC Z9.9.
       01  R3-E PIC Z9.99.
       01  R4-E PIC +99.
       PROCEDURE DIVISION.
       P0.
           COMPUTE R1 = 7 * 6 - 2 / 4.
           IF R1 = 41.5
           MOVE R1 TO R1-E
           DISPLAY "C1 " R1-E " OK"
           ELSE
           MOVE R1 TO R1-E
           DISPLAY "C1 " R1-E " BAD".
           ADD 0.1 0.2 GIVING R2.
           IF R2 = 0.3
           MOVE R2 TO R2-E
           DISPLAY "C2 " R2-E " OK"
           ELSE
           MOVE R2 TO R2-E
           DISPLAY "C2 " R2-E " BAD".
           DIVIDE 10 BY 4 GIVING R3.
           IF R3 = 2.5
           MOVE R3 TO R3-E
           DISPLAY "C3 " R3-E " OK"
           ELSE
           MOVE R3 TO R3-E
           DISPLAY "C3 " R3-E " BAD".
           SUBTRACT 20 FROM 8 GIVING R4.
           IF R4 = -12
           MOVE R4 TO R4-E
           DISPLAY "C4 " R4-E " OK"
           ELSE
           MOVE R4 TO R4-E
           DISPLAY "C4 " R4-E " BAD".
           EXIT PROGRAM.
       END PROGRAM P11AR.
      *>--- test
      *> id: 1985-GR-III_2-p119
      *> rules: [1985-GR-III.2-p119]
      *> accept: [85]
      *>---
      *> §1985:III.2 p119 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HIEND.
      * III.2 p119: the high order end is the leftmost character: a
      * JUSTIFIED RIGHT receiver truncates there, a numeric receiver
      * truncates its leftmost digits.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  J               PIC X(2) JUSTIFIED RIGHT.
       01  N               PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO J.
           MOVE 1234 TO N.
           MOVE N TO N-E
           DISPLAY "J=" J " N=" N-E.
           EXIT PROGRAM.
       END PROGRAM HIEND.
      *>--- test
      *> id: 1985-GR-III_2-p122
      *> rules: [1985-GR-III.2-p122, 1985-GR-III.2-p92]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:III.2 p122; §1985:III.2 p92 ((section preamble)). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODES.
      * EXTEND MODE (1985 III.2 P92) AND I-O MODE (P122): IN EXTEND
      * MODE A READ FAILS WITH STATUS 47 AND A WRITE APPENDS; IN I-O
      * MODE READ AND REWRITE SUCCEED AND WRITE FAILS WITH STATUS 48.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "MODES1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       01  S4 PIC XX.
       01  S5 PIC XX.
       01  GOT PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1P.
           EXIT.
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT F1.
           MOVE "AAAA" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN EXTEND F1.
           READ F1.
           MOVE ST1 TO S1.
           MOVE "BBBB" TO R1.
           WRITE R1.
           MOVE ST1 TO S2.
           CLOSE F1.
           OPEN I-O F1.
           READ F1.
           MOVE ST1 TO S3.
           MOVE "CCCC" TO R1.
           REWRITE R1.
           MOVE ST1 TO S4.
           WRITE R1.
           MOVE ST1 TO S5.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           MOVE R1 TO GOT (1:4).
           READ F1.
           MOVE R1 TO GOT (5:4).
           CLOSE F1.
           IF S1 = "47" AND S2 = "00" AND S3 = "00" AND S4 = "00"
              AND S5 = "48" AND GOT = "CCCCBBBB"
               DISPLAY "PASS MODES " S1 S2 S3 S4 S5 " " GOT
           ELSE
               DISPLAY "FAIL MODES " S1 S2 S3 S4 S5 " " GOT.
           EXIT PROGRAM.
       END PROGRAM MODES.
      *>--- test
      *> id: 1985-GR-III_2-p122-use-47-85
      *> rules: [1985-GR-III.2-p122, 1985-GR-III.2-p92]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "The execution of a READ statement is
      *> attempted on a file not open in the input or I-O mode"
      *> The four open modes: I-O reads and rewrites, EXTEND appends
      *> after the last record; a READ of a file open in the extend
      *> mode ends 47.
      *> Sibling of the withdrawn 1985-GR-III_2-p122 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODES47.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "MODES47.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       01  GOT PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1P.
           DISPLAY "USE " ST1.
           EXIT PROGRAM.
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT F1.
           MOVE "AAAA" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN I-O F1.
           READ F1.
           MOVE ST1 TO S1.
           MOVE "CCCC" TO R1.
           REWRITE R1.
           MOVE ST1 TO S2.
           CLOSE F1.
           OPEN EXTEND F1.
           MOVE "BBBB" TO R1.
           WRITE R1.
           MOVE ST1 TO S3.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           MOVE R1 TO GOT (1:4).
           READ F1.
           MOVE R1 TO GOT (5:4).
           CLOSE F1.
           DISPLAY "MODES " S1 S2 S3 " " GOT.
           OPEN EXTEND F1.
           READ F1.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM MODES47.
      *>--- test
      *> id: 1985-GR-III_2-p122-use-48-85
      *> rules: [1985-GR-III.2-p122, 1985-GR-III.2-p92]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> The four open modes: I-O reads and rewrites, EXTEND appends
      *> after the last record; a WRITE to a file open in the I-O
      *> mode ends 48.
      *> Sibling of the withdrawn 1985-GR-III_2-p122 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODES48.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "MODES48.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  S1 PIC XX.
       01  S2 PIC XX.
       01  S3 PIC XX.
       01  GOT PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       D1P.
           DISPLAY "USE " ST1.
           EXIT PROGRAM.
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT F1.
           MOVE "AAAA" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN I-O F1.
           READ F1.
           MOVE ST1 TO S1.
           MOVE "CCCC" TO R1.
           REWRITE R1.
           MOVE ST1 TO S2.
           CLOSE F1.
           OPEN EXTEND F1.
           MOVE "BBBB" TO R1.
           WRITE R1.
           MOVE ST1 TO S3.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           MOVE R1 TO GOT (1:4).
           READ F1.
           MOVE R1 TO GOT (5:4).
           CLOSE F1.
           DISPLAY "MODES " S1 S2 S3 " " GOT.
           OPEN I-O F1.
           READ F1.
           MOVE "DDDD" TO R1.
           WRITE R1.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM MODES48.
      *>--- test
      *> id: 1985-GR-III_2-p124
      *> rules: [1985-GR-III.2-p124, 1985-SR-III.2-p115]
      *> accept: [85]
      *>---
      *> §1985:III.2 p124; §1985:III.2 p115 ((section preamble)). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDENT.
      * III.2 p124 and p115: an identifier with qualifier, subscript and
      * reference-modifier; a function-identifier of an alphanumeric
      * function with a reference-modifier used where an identifier is
      * permitted; an integer function in an arithmetic expression.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  R  OCCURS 3 TIMES.
               10  F       PIC X(4).
       01  G2.
           05  R  OCCURS 3 TIMES.
               10  F       PIC X(4).
       01  W               PIC X(2).
       01  N               PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE "AAAABBBBCCCC" TO G1.
           MOVE "XXXXYYYYZZZZ" TO G2.
           MOVE F OF R OF G1 (2) (2:2) TO W.
           DISPLAY "ID=" W.
           MOVE FUNCTION UPPER-CASE ("abcdef") (3:2) TO W.
           DISPLAY "FN=" W.
           DISPLAY "FD=" FUNCTION UPPER-CASE ("xyz") (2:1).
           COMPUTE N = FUNCTION INTEGER (2.5) + FUNCTION MOD (7 3).
           MOVE N TO N-E
           DISPLAY "AR=" N-E.
           EXIT PROGRAM.
       END PROGRAM IDENT.
      *>--- test
      *> id: 1985-GR-III_2-p126
      *> rules: [1985-GR-III.2-p126]
      *> portable: unverified
      *>---
      *> §1985:III.2 p126 ((section preamble)). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2241 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPNAMEX.
      * Refusal twin of IMPNAME.cob, the one line changed: FOOBAR names
      * no feature of this implementor's system (1985 III.2 p126).
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           FOOBAR IS CON
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IMPNAME VIA CONSOLE" UPON CON.
           IF SW1-OFF
               DISPLAY "SW1 OFF"
           ELSE
               DISPLAY "SW1 ON".
           DISPLAY "IMPNAME PASS".
           STOP RUN.
