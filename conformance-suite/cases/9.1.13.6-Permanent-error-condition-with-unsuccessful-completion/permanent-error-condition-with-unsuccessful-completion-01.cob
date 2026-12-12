      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5811_read_odo_past_maximum_by_edition
      *> rules: [GR-9.1.13.6-4]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      * §2023:9.1.13.6 GR4b is a 2023 condition: I-O status 34 for a READ
      * of a record whose OCCURS DEPENDING ON item makes it longer than
      * the file description's maximum. The 1985, 2002 and 2014 status
      * lists have no such condition, so a READ there is successful: 00
      * and no permanent error (§1985:IX.4.5.4 GR18 - a record longer
      * than the file's maximum is still read; the READ is successful).
      * The record "11ABCDEFGHIJ" is 12 bytes, the FD's maximum; its
      * count 11 would make the 2-byte count plus 11 = 13 bytes.
      * The second READ, a legal count 03, shows the permanent error is
      * in effect after the 2023 34 only (the .2023.out).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5811ED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OD ASSIGN TO "pb5811s.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT ODW ASSIGN TO "pb5811s.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT ODR ASSIGN TO "pb5811r.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKR FILE STATUS IS FS.
           SELECT ODRW ASSIGN TO "pb5811r.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKW.
       DATA DIVISION.
       FILE SECTION.
       FD  OD.
       01  OD-R.
           05 OD-N PIC 99.
           05 OD-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON OD-N.
       FD  ODW.
       01  ODW-R PIC X(12).
       FD  ODR.
       01  ODR-R.
           05 ODR-N PIC 99.
           05 ODR-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON ODR-N.
       FD  ODRW.
       01  ODRW-R PIC X(12).
       WORKING-STORAGE SECTION.
       01  FS  PIC XX.
       01  RKR PIC 9.
       01  RKW PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT ODW.
           MOVE "11ABCDEFGHIJ" TO ODW-R.
           WRITE ODW-R.
           MOVE "03ABCDEFGHIJ" TO ODW-R.
           WRITE ODW-R.
           CLOSE ODW.
           OPEN INPUT OD.
           READ OD AT END CONTINUE.
           DISPLAY "SEQ1 " FS.
           READ OD AT END CONTINUE.
           DISPLAY "SEQ2 " FS.
           CLOSE OD.
           OPEN OUTPUT ODRW.
           MOVE 1 TO RKW.
           MOVE "11ABCDEFGHIJ" TO ODRW-R.
           WRITE ODRW-R INVALID KEY CONTINUE.
           MOVE 2 TO RKW.
           MOVE "03ABCDEFGHIJ" TO ODRW-R.
           WRITE ODRW-R INVALID KEY CONTINUE.
           CLOSE ODRW.
           OPEN INPUT ODR.
           MOVE 1 TO RKR.
           READ ODR INVALID KEY CONTINUE.
           DISPLAY "REL1 " FS.
           MOVE 2 TO RKR.
           READ ODR INVALID KEY CONTINUE.
           DISPLAY "REL2 " FS.
           CLOSE ODR.
           EXIT PROGRAM.
       END PROGRAM PB5811ED.
      *>--- test
      *> id: pb5815_print_file_open_no_use_no_status
      *> rules: [GR-9.1.13.6-6, GR-14.9.27.4-16, GR-14.9.27.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5815 - the exception path of the print file's OPEN
      *> 37 with neither a USE declarative nor a FILE STATUS item. A
      *> record sequential file written AFTER ADVANCING carries its
      *> print controls between its records, so it does not support
      *> read operations (docs/CONFORMANCE.md DOC-A.1-146 (c')) and
      *> OPEN INPUT is status 37
      *> (§2023:9.1.13.6 GR6a.3: "the INPUT phrase is specified but the
      *> file will not support read operations").
      *> With nothing to receive it, the permanent error ends the run
      *> unit (WiseOwl: EC-I-O-PERMANENT-ERROR, fatal), so BEFORE OPEN
      *> is the only line. Fails if the OPEN succeeds or the error is
      *> passed over (AFTER OPEN printed).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5815NS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb5815n.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  PA.
       01  RA PIC X(3).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT PA.
           MOVE "A01" TO RA. WRITE RA AFTER ADVANCING 2 LINES.
           CLOSE PA.
           DISPLAY "BEFORE OPEN".
           OPEN INPUT PA.
           DISPLAY "AFTER OPEN".
           GOBACK.
       END PROGRAM PB5815NS.
      *>--- test
      *> id: pb5815_print_file_open_use_declarative
      *> rules: [GR-9.1.13.6-6, GR-14.9.27.4-16, GR-14.9.27.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5815 - the exception paths of the print file's OPEN
      *> 37, with a USE declarative and with an OPTIONAL file. A record
      *> sequential file written AFTER ADVANCING carries its print
      *> controls between its records, so it does not support read
      *> operations (docs/CONFORMANCE.md DOC-A.1-146 (c')) and OPEN
      *> INPUT is status 37
      *> (§2023:9.1.13.6 GR6a.3: "the INPUT phrase is specified but the
      *> file will not support read operations").
      *> Why each leg can fail:
      *>   PA  no FILE STATUS, a USE AFTER STANDARD ERROR on PA: the 37
      *>       executes the USE procedure (DECL PA) and execution goes
      *>       on (AFTER OPEN). Fails if the OPEN succeeds (no DECL PA)
      *>       or the 37 bypasses the declarative (a fatal stop, no
      *>       AFTER OPEN).
      *>   PO  an OPTIONAL file described with LINAGE, absent: it is a
      *>       print file by its description, and the read capability
      *>       is asked before presence, so OPEN INPUT is 37, not the
      *>       successful open of an absent optional file. Fails if
      *>       the absent file's open answers first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5815US.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb5815u.dat".
           SELECT OPTIONAL PO ASSIGN TO "pb5815o-absent.dat"
               FILE STATUS IS SO.
       DATA DIVISION.
       FILE SECTION.
       FD  PA.
       01  RA PIC X(3).
       FD  PO LINAGE IS 5 LINES.
       01  RO PIC X(3).
       WORKING-STORAGE SECTION.
       01  SO PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON PA.
       D1. DISPLAY "DECL PA".
       END DECLARATIVES.
       M SECTION.
       M1.
           OPEN OUTPUT PA.
           MOVE "A01" TO RA. WRITE RA AFTER ADVANCING 2 LINES.
           CLOSE PA.
           OPEN INPUT PA.
           DISPLAY "AFTER OPEN".
           OPEN INPUT PO.
           DISPLAY "PO OPEN INPUT " SO.
           GOBACK.
       END PROGRAM PB5815US.
      *>--- test
      *> id: pb5815_print_file_not_read_back
      *> rules: [GR-9.1.13.6-6, GR-14.9.27.4-16, GR-14.9.27.4-4, GR-12.4.5.5.3-2, GR-12.4.5.10.3-3, GR-14.9.51.4-17, GR-14.9.51.4-18, GR-12.4.5.11.4-5, GR-14.9.27.4-10, GR-9.1.13.6-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5815 - the 2023 twin of
      *> VII.4.3@1985-OPEN-STATEMENT/pb5815_print_file_not_read_back_85:
      *> a record sequential PRINT file is not read back, at every
      *> edition. A file written with the ADVANCING phrase (and every
      *> plain WRITE of it) or described with a LINAGE clause carries
      *> its print controls between its records, so a READ cannot
      *> return the records in the predecessor-successor order that
      *> "is established by the order of execution of WRITE
      *> statements" (§2023:14.9.51.4 GR17). The determination
      *> (docs/CONFORMANCE.md DOC-A.1-146 (c')) is that such a file
      *> does not support read operations, so OPEN INPUT is status 37
      *> (§2023:9.1.13.6 GR6a.3: "the INPUT phrase is specified but
      *> the file will not support read operations") and so is OPEN
      *> I-O (§2023:9.1.13.6 GR6a.2: "the I-O phrase is specified but
      *> the file will not support the input and output operations");
      *> a READ or REWRITE of the file not open is 47 or 49.
      *> Why each leg can fail:
      *>   PA  AFTER ADVANCING 2, then a plain WRITE: OPEN INPUT and
      *>       OPEN I-O are 37 where a fixed-block READ would return
      *>       00 with print controls in the record (the defect);
      *>       READ is 47. OPEN EXTEND still writes: 00.
      *>   PL  LINAGE IS 5 LINES, two plain WRITEs: OPEN I-O is 37
      *>       where it was 00 and REWRITE overwrote a line end;
      *>       REWRITE is then 49; OPEN INPUT is 37.
      *>   PD  the only ADVANCING WRITE never executes: the file is a
      *>       print file by its description, so OPEN INPUT is 37
      *>       where three wrong records were read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5815PRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "pb5815a.dat" FILE STATUS IS SA.
           SELECT PL ASSIGN TO "pb5815l.dat" FILE STATUS IS SL.
           SELECT PD ASSIGN TO "pb5815d.dat" FILE STATUS IS SX.
       DATA DIVISION.
       FILE SECTION.
       FD  PA.
       01  RA PIC X(3).
       FD  PL LINAGE IS 5 LINES.
       01  RL PIC X(6).
       FD  PD.
       01  RX PIC X(4).
       WORKING-STORAGE SECTION.
       01  SA PIC XX.
       01  SL PIC XX.
       01  SX PIC XX.
       01  SW PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PA.
           MOVE "A01" TO RA. WRITE RA AFTER ADVANCING 2 LINES.
           MOVE "A02" TO RA. WRITE RA.
           DISPLAY "PA WRITE " SA.
           CLOSE PA.
           OPEN INPUT PA.
           DISPLAY "PA OPEN INPUT " SA.
           READ PA AT END DISPLAY "PA AT END".
           DISPLAY "PA READ " SA.
           OPEN I-O PA.
           DISPLAY "PA OPEN I-O " SA.
           OPEN EXTEND PA.
           DISPLAY "PA OPEN EXTEND " SA.
           MOVE "A03" TO RA. WRITE RA.
           DISPLAY "PA WRITE " SA.
           CLOSE PA.
           DISPLAY "PA CLOSE " SA.
           OPEN OUTPUT PL.
           MOVE "LIN001" TO RL. WRITE RL.
           MOVE "LIN002" TO RL. WRITE RL.
           CLOSE PL.
           OPEN I-O PL.
           DISPLAY "PL OPEN I-O " SL.
           MOVE "REW001" TO RL. REWRITE RL.
           DISPLAY "PL REWRITE " SL.
           OPEN INPUT PL.
           DISPLAY "PL OPEN INPUT " SL.
           OPEN OUTPUT PD.
           MOVE "WXYZ" TO RX. WRITE RX.
           IF SW = 1
               WRITE RX AFTER ADVANCING 1 LINE.
           CLOSE PD.
           OPEN INPUT PD.
           DISPLAY "PD OPEN INPUT " SX.
           GOBACK.
       END PROGRAM PB5815PRT.
      *>--- test
      *> id: open_fixed_attribute_conflict
      *> rules: [GR-9.1.13.6-7, GR-12.4.5.10.3-1, GR-14.9.27.4-10, DOC-A.1-129]
      *> accept: [85, 2002]
      *> portable: unverified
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
      *> id: open_fixed_attribute_conflict_ix
      *> rules: [GR-9.1.13.6-7, GR-12.4.5.6.4-3, GR-12.4.5.12.4-3, GR-14.9.27.4-10, DOC-A.1-129]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNFATIX.
      *> ISO/IEC 1989:2023 §2023:14.9.27.4 GR10 — the INDEXED half of the
      *> Annex A.1 item 129 validated set (kb/Work PB193). §2023:9.1.6 names
      *> "prime record key, alternate record keys, SUPPRESS WHEN
      *> attribute ... the collating sequence of the keys for indexed
      *> files" among the attributes fixed when a file is created;
      *> WiseOwl COBOL records and validates the KEY COUNT and each key's
      *> window, DUPLICATES, SUPPRESS WHEN value and collating
      *> sequence. The organization / record-size / record-type
      *> attributes are the 85 twin, open_fixed_attribute_conflict.
      *>
      *> A key-geometry mismatch is the sharpest case GR10 exists for:
      *> the index of an indexed file IS its key descriptors, so a
      *> connector that slices a different window reads records by a
      *> key the file was never built on — silently, and with no
      *> record-length arithmetic to notice.
      *>
      *> WHERE the file records them is the store's OWN HEADER, in
      *> the data file, as a real ISAM file keeps its key definitions
      *> — owner decision 2026-09-07 (kb/Work PB802: "Let's match
      *> GNUCobol's implementation in spirit. No sidecar of any
      *> type."), which replaced the catalog sidecar PB193 landed.
      *> The expectations below did NOT move when it did: the key
      *> table changed homes and the answers did not.
      *>
      *> The key half of the set — and only the key half — has a
      *> documented runtime opt-out, WISEOWL_COBOL_KEYCHECK=OFF
      *> (CONFORMANCE.md DOC-A.1-129), which no COBOL program can
      *> set; FixedFileAttributeFormatTests pins both of its arms.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *> The subject: one prime key, a 4-byte window at offset 0.
           SELECT IX-A ASSIGN TO "opnfatix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS A-KEY
               FILE STATUS IS A-ST.
      *> Same offset, a SIX-byte prime key window.
           SELECT IX-B ASSIGN TO "opnfatix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS B-KEY
               FILE STATUS IS B-ST.
      *> The same prime key, plus an ALTERNATE record key the file was
      *> never built with — the key COUNT differs.
           SELECT IX-C ASSIGN TO "opnfatix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS C-KEY
               ALTERNATE RECORD KEY IS C-ALT WITH DUPLICATES
               FILE STATUS IS C-ST.
      *> The MATCHING connector — every validated attribute agrees.
           SELECT IX-D ASSIGN TO "opnfatix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS D-KEY
               FILE STATUS IS D-ST.
       DATA DIVISION.
       FILE SECTION.
       FD IX-A.
       01 A-REC.
           05 A-KEY  PIC X(4).
           05 A-DATA PIC X(16).
       FD IX-B.
       01 B-REC.
           05 B-KEY  PIC X(6).
           05 B-DATA PIC X(14).
       FD IX-C.
       01 C-REC.
           05 C-KEY  PIC X(4).
           05 C-ALT  PIC X(5).
           05 C-REST PIC X(11).
       FD IX-D.
       01 D-REC.
           05 D-KEY  PIC X(4).
           05 D-DATA PIC X(16).
       WORKING-STORAGE SECTION.
       01 A-ST PIC XX.
       01 B-ST PIC XX.
       01 C-ST PIC XX.
       01 D-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
      *> 1. §2023:14.9.27.4 GR18 — the OPEN OUTPUT creates the file, so
      *>    §2023:9.1.6 fixes its key attributes here: ONE key, the 4-byte
      *>    window at offset 0, no duplicates, no SUPPRESS WHEN, the
      *>    native collating sequence (§2023:12.4.5.3 GR6 — no COLLATING
      *>    SEQUENCE clause applies).
      *>    The two records are released in ASCENDING prime key order
      *>    because the access mode is sequential: §2023:9.1.13.5 GR1
      *>    makes a violation of "the ascending sequence requirements
      *>    for successive record key values" the '21' sequence error,
      *>    and each WRITE's status is displayed so a golden can never
      *>    pass with a record that silently never reached the file.
           OPEN OUTPUT IX-A
           MOVE "K001" TO A-KEY
           MOVE "FIRST" TO A-DATA
           WRITE A-REC
           DISPLAY "I1-W1=" A-ST
           MOVE "K002" TO A-KEY
           MOVE "SECOND" TO A-DATA
           WRITE A-REC
           DISPLAY "I1-W2=" A-ST
           CLOSE IX-A
           DISPLAY "I1-MAKE=" A-ST
      *> 2. A six-byte prime key window over a file whose prime key is
      *>    four bytes: the key descriptors differ, so GR10's
      *>    comparison fails and the OPEN is unsuccessful with '39'.
           OPEN INPUT IX-B
           DISPLAY "I2-KEYLEN=" B-ST
      *> 3. The prime key agrees but the file has no alternate index:
      *>    the number of record keys differs — '39'.
           OPEN INPUT IX-C
           DISPLAY "I3-ALTCOUNT=" C-ST
      *> 4. Every validated attribute agrees: '00', and the file reads
      *>    in prime-key order (§2023:14.9.27.4 GR14 — the file position
      *>    indicator is set to the lowest collating position and the
      *>    prime record key is the key of reference).
           OPEN INPUT IX-D
           DISPLAY "I4-MATCH=" D-ST
           READ IX-D
               AT END DISPLAY "I4-UNEXPECTED-AT-END"
           END-READ
           DISPLAY "K=[" D-KEY "] D=[" D-DATA "]"
           CLOSE IX-D
           GOBACK.
       END PROGRAM OPNFATIX.
      *>--- test
      *> id: delete_file_attribute_set_empty
      *> rules: [GR-9.1.13.6-7, GR-14.9.10.4-18, GR-14.9.10.4-19, DOC-A.1-50]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELFAES19.
      *> §2023:14.9.10.4 GR19: "The implementor shall define which of the
      *> fixed-file attributes are validated during the execution of the
      *> DELETE FILE statement." WiseOwl COBOL's definition is THE EMPTY SET
      *> (docs/CONFORMANCE.md §7, Annex A.1 item 50 — required and
      *> required to be documented). An empty set is a legal definition:
      *> GR19 requires the implementor to DEFINE the set, never that it
      *> be non-empty.
      *>
      *> The consequence GR18 states is what this golden pins. GR18 sets
      *> '39' when "the attributes of the file connector referenced by
      *> file-name-1 and the fixed file attributes of the physical file"
      *> do not match. With no attribute validated, no mismatch is
      *> detectable, so '39' is unreachable from DELETE FILE BY
      *> DEFINITION rather than by omission — and a DELETE FILE issued
      *> through a connector whose attributes contradict the physical
      *> file's must still succeed.
      *>
      *> F-KILL contradicts F-MAKE in TWO of the attributes §2023:9.1.6 names
      *> as fixed: the ORGANIZATION ("the primary attribute") and the
      *> logical record size in bytes (20 vs 40).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-MAKE ASSIGN TO "dfaes.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS MK-ST.
           SELECT F-KILL ASSIGN TO "dfaes.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS KL-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-MAKE.
       01 MK-REC PIC X(20).
       FD F-KILL.
       01 KL-REC PIC X(40).
       WORKING-STORAGE SECTION.
       01 MK-ST PIC XX.
       01 KL-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> Create the physical file through the 20-byte record-sequential
      *> connector. §2023:9.1.13.2: successful completion is '00'.
           OPEN OUTPUT F-MAKE. DISPLAY "OPENOUT=" MK-ST.
           MOVE "EMPTY ATTRIBUTE SET " TO MK-REC. WRITE MK-REC.
           DISPLAY "WRITE=" MK-ST.
      *> GR13 requires the connector not be open at the DELETE FILE.
           CLOSE F-MAKE. DISPLAY "CLOSE=" MK-ST.
      *> THE SUBJECT. Two fixed file attributes contradict the physical
      *> file, and the file is deleted anyway with GR20 a)'s '00' — the
      *> empty validated set means GR18 finds nothing to compare.
           DELETE FILE F-KILL. DISPLAY "DELMISMATCH=" KL-ST.
      *> The deletion was real, not merely reported: GR14's '05' is the
      *> SUCCESSFUL status for an absent file, and an OPEN INPUT of a
      *> non-optional absent file is '35' (§2023:9.1.13.4).
           DELETE FILE F-KILL. DISPLAY "DELAGAIN=" KL-ST.
           OPEN INPUT F-MAKE. DISPLAY "OPENGONE=" MK-ST.
           GOBACK.
       END PROGRAM DELFAES19.
