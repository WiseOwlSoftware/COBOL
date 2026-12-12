      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5158_io_phrases_reversed
      *> rules: [FMT-14.9.30.2, FMT-14.9.51.2, FMT-14.9.35.2, FMT-14.9.41.2, FMT-14.9.10.2, SR-14.9.34.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5158. The input-output conditional phrases, each
      *> written NOT phrase first. ISO/IEC 1989:2002 Annex F.2 item
      *> 33: "The conditional phrases in the ... DELETE, ... READ,
      *> ... REWRITE, START, ... and WRITE statements may be
      *> specified in any order" (§2002:F.2, cite.py OK); the 2023
      *> formats enclose each pair in choice indicators, whose
      *> "alternatives may be specified in any order" (5.2.6.4,
      *> cite.py OK); RETURN 14.9.34.3 SR4: "The AT END phrase and
      *> the NOT AT END phrase, when specified, may be written in
      *> reversed order" (cite.py OK). COBOL-85 refuses the program
      *> (§1985:IV.2.1), so it is accepted from 2002.
      *> Why each leg can fail: a compiler that binds the phrases by
      *> position instead of by role runs the wrong arm.
      *> Expected values: the first READ delivers the one record (NOT
      *> AT END), the second finds no next record, the at-end
      *> condition (14.9.30.4, AT END); a WRITE of a key already in
      *> the file and a READ, START or DELETE of a key that is not
      *> are the invalid key condition (9.1.14, cite.py OK), the
      *> others succeed (NOT INVALID KEY); the sort returns its one
      *> record and then meets the at-end condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5158IO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5158SF.DAT".
           SELECT IX ASSIGN TO "PB5158IX.DAT" ORGANIZATION INDEXED
               ACCESS MODE DYNAMIC RECORD KEY IK.
           SELECT SR ASSIGN TO "PB5158SR.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC PIC X(10).
       FD  IX.
       01  IREC.
           05 IK  PIC X(4).
           05 ID1 PIC X(6).
       SD  SR.
       01  RREC PIC X(10).
       PROCEDURE DIVISION.
       P0 SECTION.
       P1.
           OPEN OUTPUT SF.
           MOVE "B" TO SREC.
           WRITE SREC.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF NOT AT END DISPLAY "R1 NOT " SREC
               AT END DISPLAY "R1 END" END-READ.
           READ SF NOT AT END DISPLAY "R2 NOT " SREC
               AT END DISPLAY "R2 END" END-READ.
           CLOSE SF.
           OPEN OUTPUT IX.
           MOVE "K001" TO IK.
           MOVE "DATA" TO ID1.
           WRITE IREC NOT INVALID KEY DISPLAY "W1 NOT"
               INVALID KEY DISPLAY "W1 INV" END-WRITE.
           WRITE IREC NOT INVALID KEY DISPLAY "W2 NOT"
               INVALID KEY DISPLAY "W2 INV" END-WRITE.
           CLOSE IX.
           OPEN I-O IX.
           MOVE "K999" TO IK.
           READ IX KEY IS IK NOT INVALID KEY DISPLAY "RD NOT"
               INVALID KEY DISPLAY "RD INV" END-READ.
           MOVE "K001" TO IK.
           READ IX KEY IS IK NOT INVALID KEY DISPLAY "RD NOT"
               INVALID KEY DISPLAY "RD INV" END-READ.
           REWRITE IREC NOT INVALID KEY DISPLAY "RW NOT"
               INVALID KEY DISPLAY "RW INV" END-REWRITE.
           MOVE "K999" TO IK.
           START IX KEY = IK NOT INVALID KEY DISPLAY "ST NOT"
               INVALID KEY DISPLAY "ST INV" END-START.
           DELETE IX RECORD NOT INVALID KEY DISPLAY "DL NOT"
               INVALID KEY DISPLAY "DL INV" END-DELETE.
           MOVE "K001" TO IK.
           DELETE IX RECORD NOT INVALID KEY DISPLAY "DL NOT"
               INVALID KEY DISPLAY "DL INV" END-DELETE.
           CLOSE IX.
           SORT SR ON ASCENDING KEY RREC USING SF
               OUTPUT PROCEDURE P2.
           GOBACK.
       P2 SECTION.
       P3.
           RETURN SR NOT AT END DISPLAY "RT NOT " RREC
               AT END DISPLAY "RT END" END-RETURN.
           RETURN SR NOT AT END DISPLAY "RT NOT " RREC
               AT END DISPLAY "RT END" END-RETURN.
       END PROGRAM PB5158IO.
      *>--- test
      *> id: pb6070_line_sequential_varying_max_above_descriptions
      *> rules: [GR-13.18.43.4-7, GR-13.18.43.4-15, GR-14.9.30.4-15]
      *> accept: [2023]
      *>---
      *> READ of a LINE SEQUENTIAL file whose RECORD IS VARYING ... TO integer-3 exceeds its one record
      *> description (80 positions); integer-3 is 120.
      *> §2023:13.18.43.4 GR7: "Integer-3 specifies the maximum number of bytes in any record of the file."
      *> §2023:13.18.43.4 GR15: DEPENDING ON's item "will indicate the number of bytes in the record just read".
      *> §2023:14.9.30.4 GR15: a record longer than the maximum size "is truncated on the right to the maximum
      *>   size", the READ is successful with status '06', and "the file position indicator will reference the
      *>   next unread character in the record".
      *> The maximum a record of this file has is the clause's 120, so:
      *> line 1 (100 positions, A to column 99 and Z in column 100): inside the maximum, FS=00 and DR=100,
      *>   INTO sends the 100 positions (§2023:13.18.43.4 GR16a), so W(100:1) is Z.
      *> line 2 (130 positions, B and a Y in column 130): truncated to 120, FS=06 and DR=120; the next READ
      *>   delivers the remaining 10 positions (columns 121 to 130): FS=00, DR= 10, and W(10:1) is Y.
      *> then end of file, FS=10.
      *> EXPECTED OUTPUT, derived: the five lines below.
      *> Each leg can fail: a bound at the description's 80 positions made line 1 status 06 with DR=80.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6070A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB6070A.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT FR ASSIGN TO "PB6070A.DAT"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD FW.
       01 RW PIC X(130).
       FD FR RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DR.
       01 R80 PIC X(80).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 DR PIC 999.
       01 DRE PIC ZZ9.
       01 W PIC X(130).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FW.
           MOVE SPACES TO RW.
           MOVE ALL "A" TO RW(1:99).
           MOVE "Z" TO RW(100:1).
           WRITE RW.
           MOVE ALL "B" TO RW(1:129).
           MOVE "Y" TO RW(130:1).
           WRITE RW.
           CLOSE FW.
           OPEN INPUT FR.
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DRE.
           DISPLAY "FS=" FS " DR=" DRE " W100=" W(100:1)
               " W101=" W(101:1).
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DRE.
           DISPLAY "FS=" FS " DR=" DRE " W120=" W(120:1).
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DRE.
           DISPLAY "FS=" FS " DR=" DRE " W10=" W(10:1).
           READ FR INTO W AT END DISPLAY "EOF".
           DISPLAY "FS=" FS.
           CLOSE FR.
           GOBACK.
       END PROGRAM PB6070A.
      *>--- test
      *> id: pb6070_line_sequential_varying_refused_below_2023
      *> rules: [GR-13.18.43.4-7, GR-14.9.30.4-15]
      *>---
      *> kb/Work PB6070 - the line sequential READ of pb6070_line_sequential_varying_max_above_descriptions
      *> rests on ORGANIZATION IS LINE SEQUENTIAL, introduced by COBOL-2023 (12.4.5.10.3 GR2), so it is
      *> refused below it on that gate and runs only at 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6070B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB6070B.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT FR ASSIGN TO "PB6070B.DAT"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD FW.
       01 RW PIC X(130).
       FD FR RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DR.
       01 R80 PIC X(80).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 DR PIC 999.
       01 DRE PIC ZZ9.
       01 W PIC X(130).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FW.
           MOVE SPACES TO RW.
           MOVE ALL "A" TO RW(1:99).
           MOVE "Z" TO RW(100:1).
           WRITE RW.
           MOVE ALL "B" TO RW(1:129).
           MOVE "Y" TO RW(130:1).
           WRITE RW.
           CLOSE FW.
           OPEN INPUT FR.
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DRE.
           DISPLAY "FS=" FS " DR=" DRE " W100=" W(100:1)
               " W101=" W(101:1).
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DRE.
           DISPLAY "FS=" FS " DR=" DRE " W120=" W(120:1).
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DRE.
           DISPLAY "FS=" FS " DR=" DRE " W10=" W(10:1).
           READ FR INTO W AT END DISPLAY "EOF".
           DISPLAY "FS=" FS.
           CLOSE FR.
           STOP RUN.
      *>--- test
      *> id: pb338_read_conflict_position
      *> rules: [GR-14.9.30.4-10, GR-14.9.30.4-13]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR10a — "If the record operation conflict
      *> condition exists as a result of the READ statement: a) The file
      *> position indicator is unchanged."  GR13 a) says it from the
      *> other side: "The I-O status associated with file-name-1 is
      *> updated and, if the record operation conflict condition did not
      *> occur, the file position indicator is set."
      *>
      *> THE SUBJECT.  Three legs, one per ORGANIZATION — record
      *> sequential, relative and indexed — differing in NOTHING but the
      *> ORGANIZATION clause.  Each seeds three records through a plain
      *> connector, opens two SHARING WITH ALL OTHER / LOCK MODE MANUAL
      *> connectors A and B on it, has A lock the FIRST record with
      *> READ ... WITH LOCK (§2023:12.4.5.9.4 GR5 — a manual lock is obtained
      *> only with the explicit phrase), then walks B.
      *>
      *> B1.  §2023:14.9.30.4 GR9 — "If record locking is enabled for the
      *> file connector referenced by file-name-1 and the record
      *> identified for access is locked by another file connector ...
      *> If the RETRY phrase is not specified ... the record operation
      *> conflict condition exists."  §2023:9.1.13.8 GR1 prices it '51'.
      *> The record identified for access is the FIRST existing record:
      *> B's file position indicator was established by its own OPEN, so
      *> §2023:14.9.30.4 GR21 selects "the first existing record that is
      *> selected ... regardless of whether NEXT or PREVIOUS is
      *> specified" (relative rule b, sequential rule b) / indexed rule
      *> d) 1.).  GR10 c) makes the record area undefined, so B1 shows
      *> the STATUS only.
      *>
      *> B2 — THE POINT OF THE TEST.  After the lock is released
      *> (UNLOCK, §2023:14.9.47.4 GR1), B's very next sequential READ shall
      *> deliver THAT SAME FIRST RECORD, because GR10 a) left B's file
      *> position indicator exactly where its OPEN put it.  '46' is NOT
      *> the answer: §2023:9.1.13.7 GR6 requires BOTH that "a sequential
      *> READ statement is attempted referencing a file connector open
      *> in the input or I-O mode AND NO VALID NEXT RECORD HAS BEEN
      *> ESTABLISHED" and one of its two causes, and GR10 a) is exactly
      *> §2023:14.9.30.4 GR18's "Unless otherwise specified" — GR18's blanket
      *> invalidation of the position on an unsuccessful READ is
      *> displaced here, so a valid next record IS still established.
      *> (Read the other way, GR10 a) and GR10 d) would have no
      *> observable consequence anywhere, and a '51' on a
      *> sequential-ORGANIZATION file — which has no START to reposition
      *> with — would be unrecoverable.)
      *>
      *> B3 is the control: the walk continues normally to the SECOND
      *> record, proving B2 was a re-delivery of the first and not a
      *> stalled indicator.
      *>
      *> LEG P - THE OTHER DIRECTION.  The record identified for access
      *> is direction-sensitive: §2023:14.9.30.4 GR21 relative rule c)
      *> selects the record "greater than the file position indicator if
      *> NEXT is specified or implied or is less than the file position
      *> indicator if PREVIOUS is specified", so GR10 a) has to hold for
      *> a READ PREVIOUS as well.  The relative pair is reopened (which
      *> resets both indicators, §2023:14.9.27.4 GR14); B walks forward to
      *> the third record, A then locks the SECOND with two
      *> READ ... WITH LOCK - single record locking releases the first
      *> (§2023:12.4.5.9.4 GR6) so A holds exactly that one - and B's
      *> READ PREVIOUS is refused '51'.  After the UNLOCK the SAME
      *> statement delivers the SECOND record, because B's indicator is
      *> still on the third.  Were the refused read to have moved it,
      *> the second PREVIOUS would deliver the FIRST record instead.
      *>
      *> EXPECTED, derived before it was observed:
      *>   ?-A =00, ?-B1=51, ?-B2=00 AAAAA, ?-B3=00 BBBBB   (? = S/R/I)
      *>   P-B3=00 CCCCC, P-A2=00, P-P1=51, P-P2=00 BBBBB
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB338POS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEED-S ASSIGN TO "pb338pos-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT SA ASSIGN TO "pb338pos-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STSA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT SB ASSIGN TO "pb338pos-s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STSB
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT SEED-R ASSIGN TO "pb338pos-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT RA ASSIGN TO "pb338pos-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS KRA
               FILE STATUS IS STRA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT RB ASSIGN TO "pb338pos-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS KRB
               FILE STATUS IS STRB
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT SEED-I ASSIGN TO "pb338pos-i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS I-KEY
               FILE STATUS IS ST0.
           SELECT IA ASSIGN TO "pb338pos-i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IA-KEY
               FILE STATUS IS STIA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT IB ASSIGN TO "pb338pos-i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IB-KEY
               FILE STATUS IS STIB
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD SEED-S.
       01 SS-REC PIC X(5).
       FD SA.
       01 SA-REC PIC X(5).
       FD SB.
       01 SB-REC PIC X(5).
       FD SEED-R.
       01 RS-REC PIC X(5).
       FD RA.
       01 RA-REC PIC X(5).
       FD RB.
       01 RB-REC PIC X(5).
       FD SEED-I.
       01 IS-REC.
          05 I-KEY  PIC X(2).
          05 I-DATA PIC X(5).
       FD IA.
       01 IA-REC.
          05 IA-KEY  PIC X(2).
          05 IA-DATA PIC X(5).
       FD IB.
       01 IB-REC.
          05 IB-KEY  PIC X(2).
          05 IB-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST0  PIC XX.
       01 STSA PIC XX.
       01 STSB PIC XX.
       01 STRA PIC XX.
       01 STRB PIC XX.
       01 STIA PIC XX.
       01 STIB PIC XX.
       01 KRA  PIC 9(4).
       01 KRB  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM SEED-SEQUENTIAL.
           PERFORM LEG-SEQUENTIAL.
           PERFORM SEED-RELATIVE.
           PERFORM LEG-RELATIVE.
           PERFORM SEED-INDEXED.
           PERFORM LEG-INDEXED.
           PERFORM LEG-PREVIOUS.
           GOBACK.

       SEED-SEQUENTIAL.
           OPEN OUTPUT SEED-S.
           MOVE "AAAAA" TO SS-REC.
           WRITE SS-REC.
           MOVE "BBBBB" TO SS-REC.
           WRITE SS-REC.
           MOVE "CCCCC" TO SS-REC.
           WRITE SS-REC.
           CLOSE SEED-S.

       LEG-SEQUENTIAL.
           OPEN I-O SA.
           OPEN I-O SB.
           READ SA WITH LOCK.
           DISPLAY "S-A =" STSA.
           READ SB.
           DISPLAY "S-B1=" STSB.
           UNLOCK SA RECORD.
           READ SB.
           DISPLAY "S-B2=" STSB " " SB-REC.
           READ SB.
           DISPLAY "S-B3=" STSB " " SB-REC.
           CLOSE SA.
           CLOSE SB.

       SEED-RELATIVE.
           OPEN OUTPUT SEED-R.
           MOVE "AAAAA" TO RS-REC.
           WRITE RS-REC.
           MOVE "BBBBB" TO RS-REC.
           WRITE RS-REC.
           MOVE "CCCCC" TO RS-REC.
           WRITE RS-REC.
           CLOSE SEED-R.

       LEG-RELATIVE.
           OPEN I-O RA.
           OPEN I-O RB.
           READ RA WITH LOCK.
           DISPLAY "R-A =" STRA.
           READ RB.
           DISPLAY "R-B1=" STRB.
           UNLOCK RA RECORD.
           READ RB.
           DISPLAY "R-B2=" STRB " " RB-REC.
           READ RB.
           DISPLAY "R-B3=" STRB " " RB-REC.
           CLOSE RA.
           CLOSE RB.

       SEED-INDEXED.
           OPEN OUTPUT SEED-I.
           MOVE "K1" TO I-KEY.
           MOVE "AAAAA" TO I-DATA.
           WRITE IS-REC.
           MOVE "K2" TO I-KEY.
           MOVE "BBBBB" TO I-DATA.
           WRITE IS-REC.
           MOVE "K3" TO I-KEY.
           MOVE "CCCCC" TO I-DATA.
           WRITE IS-REC.
           CLOSE SEED-I.

       LEG-INDEXED.
           OPEN I-O IA.
           OPEN I-O IB.
           READ IA WITH LOCK.
           DISPLAY "I-A =" STIA.
           READ IB.
           DISPLAY "I-B1=" STIB.
           UNLOCK IA RECORD.
           READ IB.
           DISPLAY "I-B2=" STIB " " IB-DATA.
           READ IB.
           DISPLAY "I-B3=" STIB " " IB-DATA.
           CLOSE IA.
           CLOSE IB.

       LEG-PREVIOUS.
           OPEN I-O RA.
           OPEN I-O RB.
           READ RB.
           READ RB.
           READ RB.
           DISPLAY "P-B3=" STRB " " RB-REC.
           READ RA WITH LOCK.
           READ RA WITH LOCK.
           DISPLAY "P-A2=" STRA.
           READ RB PREVIOUS RECORD.
           DISPLAY "P-P1=" STRB.
           UNLOCK RA RECORD.
           READ RB PREVIOUS RECORD.
           DISPLAY "P-P2=" STRB " " RB-REC.
           CLOSE RA.
           CLOSE RB.
       END PROGRAM PB338POS.
      *>--- test
      *> id: pb5238_read_inside_record_clause_is_no_length_conflict
      *> rules: [GR-14.9.30.4-14]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5238 - a READ of a record that lies inside the file's minimum and maximum record size is a plain successful
      *> READ, 00, whatever the sizes of the record DESCRIPTIONS the reading program has: the record length conflict, I-O status
      *> 04, is a violation of the FIXED FILE ATTRIBUTES.
      *>
      *> §2023:9.1.13.2 GR3 (checked with scripts/spec/cite.py --check): "I-O status = 04. A READ statement is successfully
      *> executed but the physical record from the file is shorter than or longer than the minimum or maximum length of records
      *> allowed for the fixed file attributes for that file."  §2023:9.1.6 names "the minimum and maximum logical record size"
      *> among those attributes, and §2023:14.9.30.4 NOTE 2 (under GR14) says the condition "will occur only when the operating
      *> environment does not check either the minimum or maximum record length as a fixed file attribute during OPEN
      *> processing or when a specific physical record within a physical file violates the fixed file attributes for that physical file".  GR14's "minimum size specified
      *> by the record description entries" is read as that same quantity: the file's minimum and maximum record size, which
      *> §2023:13.18.43.4 GR9 and GR10 take from the descriptions only when the RECORD clause omits integer-2 or integer-3.
      *> Measured against the descriptions instead, a 7-byte record under a 10-byte description would answer 04, and so would
      *> every short record of the idiom RECORD VARYING 1 TO 80 over one PIC X(80).  The 1985 text defines 04 the same way
      *> (§1985:VIII.1.3.4 GRL2.1b: "does not conform to the fixed file attributes for that file").
      *>
      *> The reading FDs have descriptions of 10 and 15 bytes under a clause of 6 to 30; the relative and indexed records are
      *> 7, 12 and 25 bytes, all inside the clause, written through an FD of 30 bytes.  Every READ is therefore 00, on both
      *> organizations, by key and in sequence, at every edition.  Why it can fail: an implementation that measures the READ
      *> against the descriptions answers 04 for the 7-byte and the 25-byte record.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5238N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW ASSIGN TO "pb5238n-r.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WK FILE STATUS IS FSW.
           SELECT RR ASSIGN TO "pb5238n-r.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FSR.
           SELECT IW ASSIGN TO "pb5238n-i.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS W-KEY FILE STATUS IS FSW.
           SELECT IR ASSIGN TO "pb5238n-i.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY FILE STATUS IS FSR.
       DATA DIVISION.
       FILE SECTION.
       FD RW RECORD IS VARYING IN SIZE FROM 6 TO 30 CHARACTERS
               DEPENDING ON LW.
       01 WA PIC X(30).
       FD RR RECORD IS VARYING IN SIZE FROM 6 TO 30 CHARACTERS
               DEPENDING ON LR.
       01 RA10 PIC X(10).
       01 RA15 PIC X(15).
       FD IW RECORD IS VARYING IN SIZE FROM 6 TO 30 CHARACTERS
               DEPENDING ON LW.
       01 IA.
          05 W-KEY PIC X(6).
          05 W-REST PIC X(24).
       FD IR RECORD IS VARYING IN SIZE FROM 6 TO 30 CHARACTERS
               DEPENDING ON LR.
       01 IA10.
          05 R-KEY PIC X(6).
          05 FILLER PIC X(4).
       01 IA15 PIC X(15).
       WORKING-STORAGE SECTION.
       01 WK PIC 9.
       01 RK PIC 9.
       01 LW PIC 99.
       01 LR PIC 99.
       01 FSW PIC XX.
       01 FSR PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RW.
           MOVE ALL "A" TO WA.
           MOVE 7 TO LW. MOVE 1 TO WK.
           WRITE WA INVALID KEY DISPLAY "W1-INV".
           MOVE 12 TO LW. MOVE 2 TO WK.
           WRITE WA INVALID KEY DISPLAY "W2-INV".
           MOVE 25 TO LW. MOVE 3 TO WK.
           WRITE WA INVALID KEY DISPLAY "W3-INV".
           CLOSE RW.
           OPEN OUTPUT IW.
           MOVE ALL "B" TO IA.
           MOVE "K00001" TO W-KEY. MOVE 7 TO LW.
           WRITE IA INVALID KEY DISPLAY "X1-INV".
           MOVE "K00002" TO W-KEY. MOVE 12 TO LW.
           WRITE IA INVALID KEY DISPLAY "X2-INV".
           MOVE "K00003" TO W-KEY. MOVE 25 TO LW.
           WRITE IA INVALID KEY DISPLAY "X3-INV".
           CLOSE IW.
           OPEN INPUT RR.
           MOVE 1 TO RK.
           READ RR INVALID KEY DISPLAY "R1-INV".
           DISPLAY "REL RANDOM 7:  " FSR.
           MOVE 2 TO RK.
           READ RR INVALID KEY DISPLAY "R2-INV".
           DISPLAY "REL RANDOM 12: " FSR.
           MOVE 3 TO RK.
           READ RR INVALID KEY DISPLAY "R3-INV".
           DISPLAY "REL RANDOM 25: " FSR.
           CLOSE RR.
           OPEN INPUT RR.
           READ RR NEXT AT END DISPLAY "N1-END".
           DISPLAY "REL NEXT 7:    " FSR.
           READ RR NEXT AT END DISPLAY "N2-END".
           DISPLAY "REL NEXT 12:   " FSR.
           READ RR NEXT AT END DISPLAY "N3-END".
           DISPLAY "REL NEXT 25:   " FSR.
           CLOSE RR.
           OPEN INPUT IR.
           MOVE "K00001" TO R-KEY.
           READ IR INVALID KEY DISPLAY "I1-INV".
           DISPLAY "IDX RANDOM 7:  " FSR.
           MOVE "K00002" TO R-KEY.
           READ IR INVALID KEY DISPLAY "I2-INV".
           DISPLAY "IDX RANDOM 12: " FSR.
           MOVE "K00003" TO R-KEY.
           READ IR INVALID KEY DISPLAY "I3-INV".
           DISPLAY "IDX RANDOM 25: " FSR.
           CLOSE IR.
           OPEN INPUT IR.
           READ IR NEXT AT END DISPLAY "M1-END".
           DISPLAY "IDX NEXT 7:    " FSR.
           READ IR NEXT AT END DISPLAY "M2-END".
           DISPLAY "IDX NEXT 12:   " FSR.
           READ IR NEXT AT END DISPLAY "M3-END".
           DISPLAY "IDX NEXT 25:   " FSR.
           CLOSE IR.
           EXIT PROGRAM.
       END PROGRAM PB5238N.
      *>--- test
      *> id: pb359_unsuccessful_read_start_position
      *> rules: [GR-14.9.30.4-18, GR-14.9.41.4-7]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> kb/Work PB359 - every unsuccessful READ and START leaves the
      *> file position indicator invalid, whatever the kind of failure,
      *> on all three organizations.
      *>
      *> "Following the unsuccessful execution of a START statement,
      *> the file position indicator is set to indicate that no valid
      *> record position has been established."
      *>   cite.py: OK  §2023:14.9.41.4 GR7  (General rules)
      *> "Unless otherwise specified, at the completion of any
      *> unsuccessful execution of a READ statement, ... the file
      *> position indicator is set to indicate that no valid record
      *> position has been established."
      *>   cite.py: OK  §2023:14.9.30.4 GR18  (General rules)
      *> "For a sequential READ statement, if the previous READ or
      *> START statement for the file connector was unsuccessful, then
      *> the READ statement is unsuccessful and the I-O status is set
      *> to '46'"
      *>   cite.py: OK  §2023:14.9.30.4 GR21  (General rules)
      *> "The open mode of the file connector referenced by file-name-1
      *> shall be input or I-O." - otherwise '47'.
      *>   cite.py: OK  §2023:14.9.41.4 GR1 ; §2023:14.9.30.4 GR2 ; §2023:9.1.13.7 GR7
      *>
      *> DERIVATION (each leg fails if an unsuccessful exit skips the
      *> invalidation, or if the invalidation outlives a reposition):
      *>   REL, ACCESS DYNAMIC, records 1 and 2 written OPEN OUTPUT.
      *>   R1 START in OUTPUT mode -> 47 (GR1). R2 READ NEXT in OUTPUT
      *>   mode -> 47 (READ GR2). CLOSE, OPEN INPUT: OPEN establishes
      *>   the position, so R3 READ NEXT -> 00 0001. R4 random READ of
      *>   key 9 -> 23 (GR29); R5 READ NEXT -> 46 (GR18 + GR21); R6
      *>   READ NEXT -> 46 again (an unsuccessful READ). R7 START KEY
      *>   = 2 -> 00, a reposition; R8 READ NEXT -> 00 0002; R9 READ
      *>   NEXT -> 10, the at end condition, so the READ is
      *>   unsuccessful (GR24); R10 READ NEXT -> 46.
      *>   IDX, ACCESS DYNAMIC, keys AAAA and BBBB. X1 START in OUTPUT
      *>   mode -> 47. CLOSE, OPEN INPUT. X2 random READ of ZZZZ -> 23
      *>   (GR32); X3 READ NEXT -> 46; X4 START KEY NOT < AAAA -> 00;
      *>   X5 READ NEXT -> 00 AAAA; X6 START KEY > ZZZZ -> 23 (no
      *>   record satisfies it); X7 READ NEXT -> 46 (START GR7).
      *>   SEQ, records S1 and S2. Q1 READ in OUTPUT mode -> 47. CLOSE,
      *>   OPEN INPUT. Q2 READ -> 00 S1; Q3 -> 00 S2; Q4 -> 10; Q5 ->
      *>   46.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB359FPI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "p359rel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS RS.
           SELECT IDXF ASSIGN TO "p359idx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK FILE STATUS IS XS.
           SELECT SEQF ASSIGN TO "p359seq.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS QS.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RR PIC X(4).
       FD IDXF.
       01 XR.
          05 XK PIC X(4).
       FD SEQF.
       01 QR PIC X(2).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 RS PIC XX.
       01 XS PIC XX.
       01 QS PIC XX.
       PROCEDURE DIVISION.
       P-REL.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE "0001" TO RR
           WRITE RR INVALID KEY DISPLAY "W1 INVALID"
           END-WRITE
           MOVE 2 TO RK
           MOVE "0002" TO RR
           WRITE RR INVALID KEY DISPLAY "W2 INVALID"
           END-WRITE
           MOVE 1 TO RK
           START RELF KEY = RK INVALID KEY CONTINUE
           END-START
           DISPLAY "R1=" RS
           READ RELF NEXT AT END CONTINUE
           END-READ
           DISPLAY "R2=" RS
           CLOSE RELF
           OPEN INPUT RELF
           READ RELF NEXT AT END CONTINUE
           END-READ
           DISPLAY "R3=" RS " " RR
           MOVE 9 TO RK
           READ RELF INVALID KEY CONTINUE
           END-READ
           DISPLAY "R4=" RS
           READ RELF NEXT AT END CONTINUE
           END-READ
           DISPLAY "R5=" RS
           READ RELF NEXT AT END CONTINUE
           END-READ
           DISPLAY "R6=" RS
           MOVE 2 TO RK
           START RELF KEY = RK INVALID KEY CONTINUE
           END-START
           DISPLAY "R7=" RS
           READ RELF NEXT AT END CONTINUE
           END-READ
           DISPLAY "R8=" RS " " RR
           READ RELF NEXT AT END CONTINUE
           END-READ
           DISPLAY "R9=" RS
           READ RELF NEXT AT END CONTINUE
           END-READ
           DISPLAY "R10=" RS
           CLOSE RELF.
       P-IDX.
           OPEN OUTPUT IDXF
           MOVE "AAAA" TO XK
           WRITE XR INVALID KEY DISPLAY "V1 INVALID"
           END-WRITE
           MOVE "BBBB" TO XK
           WRITE XR INVALID KEY DISPLAY "V2 INVALID"
           END-WRITE
           START IDXF KEY NOT < XK INVALID KEY CONTINUE
           END-START
           DISPLAY "X1=" XS
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "ZZZZ" TO XK
           READ IDXF INVALID KEY CONTINUE
           END-READ
           DISPLAY "X2=" XS
           READ IDXF NEXT AT END CONTINUE
           END-READ
           DISPLAY "X3=" XS
           MOVE "AAAA" TO XK
           START IDXF KEY NOT < XK INVALID KEY CONTINUE
           END-START
           DISPLAY "X4=" XS
           READ IDXF NEXT AT END CONTINUE
           END-READ
           DISPLAY "X5=" XS " " XK
           MOVE "ZZZZ" TO XK
           START IDXF KEY > XK INVALID KEY CONTINUE
           END-START
           DISPLAY "X6=" XS
           READ IDXF NEXT AT END CONTINUE
           END-READ
           DISPLAY "X7=" XS
           CLOSE IDXF.
       P-SEQ.
           OPEN OUTPUT SEQF
           MOVE "S1" TO QR
           WRITE QR
           MOVE "S2" TO QR
           WRITE QR
           READ SEQF AT END CONTINUE
           END-READ
           DISPLAY "Q1=" QS
           CLOSE SEQF
           OPEN INPUT SEQF
           READ SEQF AT END CONTINUE
           END-READ
           DISPLAY "Q2=" QS " " QR
           READ SEQF AT END CONTINUE
           END-READ
           DISPLAY "Q3=" QS " " QR
           READ SEQF AT END CONTINUE
           END-READ
           DISPLAY "Q4=" QS
           READ SEQF AT END CONTINUE
           END-READ
           DISPLAY "Q5=" QS
           CLOSE SEQF
           EXIT PROGRAM.
       END PROGRAM PB359FPI.
      *>--- test
      *> id: pb3569-read-next-key
      *> rules: [GR-14.9.30.4-19, FMT-14.9.30.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3569. ISO 14.9.30.2 prints the KEY phrase in Format 2
      *> (random) only, and Format 2 prints no NEXT phrase; ISO 14.9.30.4
      *> GR19: "An implicit or explicit NEXT phrase or a PREVIOUS phrase
      *> results in a sequential read" (each citation through cite.py
      *> --check). READ ... NEXT KEY IS therefore mixes the two formats
      *> whatever the access mode, and the refusal (COBOL0864 at every
      *> edition) names the one sequential-read phrase the statement
      *> wrote, NEXT, and no phrase it did not. The file is ACCESS MODE
      *> DYNAMIC, where KEY alone is a legal random read and NEXT alone a
      *> legal sequential one (GR4), so the refusal is the combination
      *> and nothing about the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3569C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB3569C.TMP"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY     PIC X(3).
           05 IX-DATA    PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT IXF
           READ IXF NEXT KEY IS IX-KEY
           END-READ
           CLOSE IXF
           STOP RUN.
      *>--- test
      *> id: l1_read_indexed_seq_walk
      *> rules: [GR-14.9.30.4-21]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR21 indexed rule e — the sequential walk when
      *> the previous operation was a successful READ and the key of
      *> reference is NOT a duplicate-permitting alternate (the prime
      *> key here).
      *> e.1 "If NEXT is specified or implied, the record to be made
      *>      available is the first existing record in the physical
      *>      file whose key value is greater than or equal to the key
      *>      value in the file position indicator."
      *> e.2 "If PREVIOUS is specified, the first existing record in
      *>      the physical file whose key value is less than or equal
      *>      to the key value in the file position indicator."
      *> e.3 "If no such record is found, the at end condition exists
      *>      and execution proceeds as indicated in General rule 24.
      *>      Otherwise, the first record in the physical file whose
      *>      key value is greater than the key of reference is made
      *>      available."
      *> Rule g sets the file position indicator to the key of the
      *> record MADE AVAILABLE, so e.1/e.2 read alone would re-deliver
      *> that same record for ever.  e.3's closing sentence is the
      *> corrective: the >= / <= of e.1/e.2 is the EXISTENCE test and
      *> the record made available is the first STRICTLY greater (and,
      *> symmetrically, strictly less).
      *>
      *> Keys 01/02/03.  N1 is rule d.1 (the previous operation is the
      *> OPEN; §2023:14.9.27.4 GR14 sets the file position indicator to "the
      *> characters that have the lowest ordinal position in the
      *> collating sequence associated with the file, and the prime
      *> record key is established as the key of reference", so the
      *> first record made available is 01).
      *> N2/N3 are e.1+e.3 -> 02 then 03; a literal
      *> ">=" walk would print 01 three times.  P1/P2 are e.2+e.3 ->
      *> 02 then 01; a literal "<=" walk would print 03 for ever.
      *> P3 is e.3's first sentence: no record has a key below 01, so
      *> the at end condition exists and the I-O status is '10'
      *> (GR24 a) and the AT END imperative runs (GR24 c).
      *> The key of reference is the PRIME key throughout, so GR27's
      *> '02' cannot arise and every successful status is '00'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RDE01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1rde01.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "01" TO R-KEY.
           MOVE "AAA" TO R-VAL.
           WRITE R.
           MOVE "02" TO R-KEY.
           MOVE "BBB" TO R-VAL.
           WRITE R.
           MOVE "03" TO R-KEY.
           MOVE "CCC" TO R-VAL.
           WRITE R.
           CLOSE F.
           OPEN INPUT F.
      *> rule d.1 - the previous operation is the OPEN.
           READ F NEXT AT END DISPLAY "N1-ATEND" END-READ.
           DISPLAY "N1=" F-ST " " R-KEY " " R-VAL.
      *> rule e.1 + e.3 - strictly greater than the key of reference.
           READ F NEXT AT END DISPLAY "N2-ATEND" END-READ.
           DISPLAY "N2=" F-ST " " R-KEY " " R-VAL.
           READ F NEXT AT END DISPLAY "N3-ATEND" END-READ.
           DISPLAY "N3=" F-ST " " R-KEY " " R-VAL.
      *> rule e.2 + e.3 - strictly less than the key of reference.
           READ F PREVIOUS AT END DISPLAY "P1-ATEND" END-READ.
           DISPLAY "P1=" F-ST " " R-KEY " " R-VAL.
           READ F PREVIOUS AT END DISPLAY "P2-ATEND" END-READ.
           DISPLAY "P2=" F-ST " " R-KEY " " R-VAL.
      *> rule e.3 first sentence - no such record, the at end condition.
           READ F PREVIOUS AT END DISPLAY "P3-ATEND=" F-ST END-READ.
           CLOSE F.
           GOBACK.
       END PROGRAM L1RDE01.
      *>--- test
      *> id: read-previous-after-open-indexed
      *> rules: [GR-14.9.30.4-21]
      *> accept: [2002, 2014, 2023]
      *> constructs: [read-previous-2002]
      *>---
      *> ISO 14.9.30.4 GR 21, the indexed-file block, rule d) 3: "If no
      *> such record is found or PREVIOUS is specified and the previous
      *> operation on the file was an OPEN statement, the at end
      *> condition exists". That is the 2023 rule. At 2002 and 2014 the
      *> rule is the ordinary comparison: §2002:14.8.29.3 GR18c.2 selects
      *> "the first existing record in the physical file whose record
      *> number or key value is less than or equal to the file position
      *> indicator", and OPEN set the indicator to "the characters that
      *> have the lowest ordinal position in the collating sequence"
      *> (§2002:14.8.26.3 GR12), so no key (K002 and K004 are above it)
      *> is selected. So P1 is at end, status 10, at every edition.
      *> P2, READ NEXT after the same OPEN, reads K002 at every
      *> edition. READ PREVIOUS is a 2002 feature.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSRPOI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX ASSIGN TO "CSRPOI"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS I-K
               FILE STATUS IS I-ST.
       DATA DIVISION.
       FILE SECTION.
       FD IDX.
       01 I-REC.
          05 I-K PIC X(4).
          05 I-V PIC X(4).
       WORKING-STORAGE SECTION.
       01 I-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX
           MOVE "K002" TO I-K
           MOVE "BBBB" TO I-V
           WRITE I-REC
           MOVE "K004" TO I-K
           MOVE "DDDD" TO I-V
           WRITE I-REC
           CLOSE IDX
           OPEN INPUT IDX
           READ IDX PREVIOUS RECORD
               AT END DISPLAY "P1=ATEND|" I-ST
               NOT AT END DISPLAY "P1=" I-K "|" I-ST
           END-READ
           CLOSE IDX
           OPEN INPUT IDX
           READ IDX NEXT RECORD
               AT END DISPLAY "P2=ATEND|" I-ST
               NOT AT END DISPLAY "P2=" I-K "|" I-ST
           END-READ
           CLOSE IDX
           GOBACK.
       END PROGRAM CSRPOI.
      *>--- test
      *> id: pb810_read_46_takes_no_at_end
      *> rules: [GR-14.9.30.4-21, GR-14.9.30.4-24, 1985-GR-VII.1.3.5-2, 1985-GR-VII.4.4.4-4, 1985-GR-VIII.4.8.4-5, 1985-GR-IX.4.5.4-4, 1985-GR-IX.4.7.4-10]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB810 -- a sequential READ whose I-O status is '46'
      *> takes NEITHER the AT END nor the NOT AT END phrase; it reaches
      *> the USE declarative through input-output exception processing.
      *>
      *> THE RULES.
      *>   python scripts/spec/cite.py --check 14.9.30.4 "the I-O status
      *>   is set to '46' and execution proceeds as indicated in General
      *>   rule 24"                          -> OK  §2023:14.9.30.4 GR21
      *>   python scripts/spec/cite.py --check 14.9.30.4 "If, during the
      *>   execution of the READ statement, the at end condition exists,
      *>   the following occurs in the order specified"
      *>                                     -> OK  §2023:14.9.30.4 GR24
      *>   python scripts/spec/cite.py --check 9.1.13.7 "I-O status = 46.
      *>   A sequential READ statement is attempted"
      *>                                     -> OK  §2023:9.1.13.7 GR6
      *>   python scripts/spec/cite.py --check 14.9.30.4 "If neither an
      *>   at end nor an invalid key condition occurs during the execution
      *>   of a READ statement, the AT END phrase or the INVALID KEY phrase
      *>   is ignored"                       -> OK  §2023:14.9.30.4 GR13
      *>   python scripts/spec/cite.py --check 14.9.30.4 "If an exception
      *>   condition that is not an at end or an invalid key condition
      *>   exists, control is transferred according to the rules in
      *>   9.1.12"                           -> OK  §2023:14.9.30.4 GR13b
      *>
      *> THE DETERMINATION (kb/Work PB810). GR24's actions are
      *> conditioned on the at end condition, and '46' is not it: it is
      *> a LOGIC ERROR (§2023:9.1.13.7 GR6). So §2023:14.9.30.4 GR13 governs --
      *> the AT END and NOT AT END phrases are ignored, and GR13 b)
      *> transfers control
      *> through §2023:9.1.12 to the applicable USE declarative, then to the
      *> end of the READ.
      *>
      *> WHY EACH LEG CAN FAIL. The first READ of each empty file is the
      *> at end condition ('10') and MUST take AT END. The second READ
      *> (and, for RLF, the READ after an unsuccessful START) MUST set
      *> '46', run the declarative once, and print neither the AT END
      *> nor the NOT AT END line -- an emitter that treated every
      *> unsuccessful status as at end prints "AT-END 46", and one that
      *> treated it as success prints "NAE". The three organizations
      *> reach the READ through two different emitter arms (sequential,
      *> and relative/indexed), so each is pinned separately.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB810R46.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb810-s.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SFS.
           SELECT RLF ASSIGN TO "pb810-r.dat"
               ORGANIZATION IS RELATIVE ACCESS IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS RFS.
           SELECT IXF ASSIGN TO "pb810-x.dat"
               ORGANIZATION IS INDEXED ACCESS IS SEQUENTIAL
               RECORD KEY IS XK
               FILE STATUS IS XFS.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQR PIC X(4).
       FD RLF.
       01 RLR PIC X(4).
       FD IXF.
       01 IXR.
          02 XK PIC X(4).
       WORKING-STORAGE SECTION.
       01 SFS PIC XX.
       01 RFS PIC XX.
       01 XFS PIC XX.
       01 RK  PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQF RLF IXF.
       D1P.
           DISPLAY "DECL " SFS " " RFS " " XFS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT SQF CLOSE SQF
           OPEN OUTPUT RLF CLOSE RLF
           OPEN OUTPUT IXF CLOSE IXF
           OPEN INPUT SQF
           READ SQF AT END DISPLAY "SQF-1 AT-END " SFS
               NOT AT END DISPLAY "SQF-1 NAE " SFS END-READ
           READ SQF AT END DISPLAY "SQF-2 AT-END " SFS
               NOT AT END DISPLAY "SQF-2 NAE " SFS END-READ
           DISPLAY "SQF-AFTER " SFS
           CLOSE SQF
           OPEN INPUT RLF
           MOVE 5 TO RK
           START RLF KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "RLF-START INVALID " RFS END-START
           READ RLF NEXT AT END DISPLAY "RLF-1 AT-END " RFS
               NOT AT END DISPLAY "RLF-1 NAE " RFS END-READ
           DISPLAY "RLF-AFTER " RFS
           CLOSE RLF
           OPEN INPUT IXF
           READ IXF AT END DISPLAY "IXF-1 AT-END " XFS
               NOT AT END DISPLAY "IXF-1 NAE " XFS END-READ
           READ IXF AT END DISPLAY "IXF-2 AT-END " XFS
               NOT AT END DISPLAY "IXF-2 NAE " XFS END-READ
           DISPLAY "IXF-AFTER " XFS
           CLOSE IXF
           EXIT PROGRAM.
       END PROGRAM PB810R46.
      *>--- test
      *> id: l1_start_dup_set_entry
      *> rules: [GR-14.9.30.4-21, GR-14.9.30.4-26]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 14.9.41.4 GR17 e) 1 - after a START the file position
      *> indicator holds a KEY VALUE and nothing else:
      *>   "The file position indicator is set to the value of the key
      *>    of reference in the first logical record whose key
      *>    satisfies the comparison"
      *> so it cannot record WHICH record of a duplicate set the search
      *> stopped on.  14.9.30.4 GR21 rule d) therefore compares the key
      *> alone when the previous operation was a START:
      *>   d.1 "If NEXT is specified or implied, the record to be made
      *>        available is the first existing record in the physical
      *>        file whose key of reference value is greater than or
      *>        equal to the key value in the file position indicator"
      *>   d.2 "If PREVIOUS is specified and the previous operation on
      *>        the file was a START statement, the first existing
      *>        record in the physical file whose key of reference
      *>        value is less than or equal to the key value in the
      *>        file position indicator."
      *> and GR26 settles which end of the duplicate set "first" names
      *> in each direction: duplicates are made available "in the same
      *> order, or, in the case of PREVIOUS, in the reverse order, in
      *> which they are released".  So a START into a duplicate set is
      *> entered at the FIRST-released record going forward and at the
      *> LAST-released record going backward, WHICHEVER DIRECTION THE
      *> START ITSELF SEARCHED IN.  Modelling the position as the pair
      *> (key, release ordinal) instead made each READ resume from the
      *> record the START stopped on and lose the rest of the set.
      *>
      *> Released OUT of prime order so release order (03,01,02) and
      *> prime order (01,02,03) disagree inside the PP set:
      *>   03/PP  01/PP  02/PP  04/QQ
      *> LEG A - FORWARD START (>= PP), then walk BACKWARD.  The
      *>   forward search stops on 03, but the FPI holds only "PP", so
      *>   d.2 enters the set at its LAST-released record: 02, 01, 03,
      *>   then at end.  Statuses are GR27 b): '02' while the record
      *>   immediately PRECEDING duplicates - 03 is first in the set,
      *>   so nothing precedes it and it reports '00'.
      *> LEG B - REVERSE START (<= PP), then walk FORWARD.  The reverse
      *>   search stops on 02, and d.1 enters the set at its
      *>   FIRST-released record: 03, 01, 02, then 04/QQ, then at end.
      *>   Statuses are GR27 a): '02' while the FOLLOWING record
      *>   duplicates - 02 is followed by 04/QQ, so it reports '00'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1STD01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1std01.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT WITH DUPLICATES
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "03" TO R-KEY.
           MOVE "PP" TO R-ALT.
           WRITE R.
           MOVE "01" TO R-KEY.
           MOVE "PP" TO R-ALT.
           WRITE R.
           MOVE "02" TO R-KEY.
           MOVE "PP" TO R-ALT.
           WRITE R.
           MOVE "04" TO R-KEY.
           MOVE "QQ" TO R-ALT.
           WRITE R.
           CLOSE F.
           OPEN INPUT F.
      *> LEG A - forward START into the duplicate set, walk backward.
           MOVE "PP" TO R-ALT.
           START F KEY IS NOT LESS R-ALT
               INVALID KEY DISPLAY "A-START-INV"
           END-START.
           DISPLAY "A0=" F-ST.
           READ F PREVIOUS AT END DISPLAY "A1-ATEND" END-READ.
           DISPLAY "A1=" F-ST " " R-KEY "/" R-ALT.
           READ F PREVIOUS AT END DISPLAY "A2-ATEND" END-READ.
           DISPLAY "A2=" F-ST " " R-KEY "/" R-ALT.
           READ F PREVIOUS AT END DISPLAY "A3-ATEND" END-READ.
           DISPLAY "A3=" F-ST " " R-KEY "/" R-ALT.
           READ F PREVIOUS AT END DISPLAY "A4-ATEND=" F-ST END-READ.
      *> LEG B - reverse START into the duplicate set, walk forward.
           MOVE "PP" TO R-ALT.
           START F KEY IS NOT GREATER R-ALT
               INVALID KEY DISPLAY "B-START-INV"
           END-START.
           DISPLAY "B0=" F-ST.
           READ F NEXT AT END DISPLAY "B1-ATEND" END-READ.
           DISPLAY "B1=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "B2-ATEND" END-READ.
           DISPLAY "B2=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "B3-ATEND" END-READ.
           DISPLAY "B3=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "B4-ATEND" END-READ.
           DISPLAY "B4=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "B5-ATEND=" F-ST END-READ.
           CLOSE F.
           GOBACK.
       END PROGRAM L1STD01.
      *>--- test
      *> id: pb6527-read-previous-after-start-seq-85
      *> rules: [GR-14.9.30.4-21, SR-14.9.41.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR21, "When the file is a sequential file",
      *> rule b: a file position indicator established by a prior
      *> successful OPEN or START statement selects the record it
      *> names "regardless of whether NEXT or PREVIOUS is specified"
      *> (kb/Work PB6527). §2023:14.9.41.3 SR2 admits START FIRST/LAST
      *> on a sequential file. Five records R1..R5 are written.
      *> The values below are read off the general rules:
      *>   START LAST selects record 5, so READ PREVIOUS delivers R5
      *>   (rule b), and the next READ PREVIOUS, now after a READ,
      *>   delivers the record whose number is less: R4 (rule c).
      *>   START FIRST selects record 1, so READ PREVIOUS delivers R1
      *>   (rule b) and READ NEXT then delivers R2 (rule c).
      *>   READ PREVIOUS then delivers R1 (rule c) and one more READ
      *>   PREVIOUS finds no record numbered below 1: rule e, the at
      *>   end condition, I-O status '10' (GR24 a).
      *>   START LAST then READ NEXT delivers R5 (rule b), and the next
      *>   READ NEXT is at end: '10'.
      *>   On an empty file START LAST finds no record: the invalid key
      *>   condition, '23' (§2023:14.9.41.4 GR21), and the READ PREVIOUS
      *>   after that unsuccessful START is unsuccessful with '46'
      *>   (GR21's opening sentence); it is not the at end condition.
      *> Below COBOL-2002 START FIRST/LAST is refused (no accept).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6527R8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQF ASSIGN TO "pb6527r8.dat"
               ORGANIZATION SEQUENTIAL ACCESS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT EMPF ASSIGN TO "pb6527r8e.dat"
               ORGANIZATION SEQUENTIAL ACCESS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SEQF.
       01 SEQ-REC PIC X(4).
       FD EMPF.
       01 EMP-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N PIC 9.
       PROCEDURE DIVISION.
           OPEN OUTPUT SEQF
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 5
               MOVE SPACES TO SEQ-REC
               STRING "R" N DELIMITED BY SIZE INTO SEQ-REC
               WRITE SEQ-REC
           END-PERFORM
           CLOSE SEQF
           OPEN INPUT SEQF
           START SEQF LAST
           DISPLAY "START LAST " FS
           READ SEQF PREVIOUS
           DISPLAY "PREV " FS " " SEQ-REC
           READ SEQF PREVIOUS
           DISPLAY "PREV " FS " " SEQ-REC
           START SEQF FIRST
           READ SEQF PREVIOUS
           DISPLAY "FIRST PREV " FS " " SEQ-REC
           READ SEQF NEXT
           DISPLAY "NEXT " FS " " SEQ-REC
           READ SEQF PREVIOUS
           DISPLAY "PREV " FS " " SEQ-REC
           READ SEQF PREVIOUS AT END DISPLAY "AT END " FS
           END-READ
           START SEQF LAST
           READ SEQF NEXT
           DISPLAY "LAST NEXT " FS " " SEQ-REC
           READ SEQF NEXT AT END DISPLAY "AT END " FS
           END-READ
           CLOSE SEQF
           OPEN OUTPUT EMPF
           CLOSE EMPF
           OPEN INPUT EMPF
           START EMPF LAST INVALID KEY DISPLAY "INVALID " FS
           END-START
           READ EMPF PREVIOUS AT END DISPLAY "AT END"
           END-READ
           DISPLAY "EMPTY PREV " FS
           CLOSE EMPF
           STOP RUN.
