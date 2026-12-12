      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2_write_open_mode_48
      *> rules: [2002-GR-14.8.47.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR1 - "If the access mode of the write file is
      *> sequential, the open mode of the write file connector shall be
      *> extend or output. Otherwise, the open mode of the write file
      *> connector shall be I-O or output. If the open mode is not as
      *> described, the execution of the WRITE statement is unsuccessful
      *> and the I-O status for the write file connector is set to '48'."
      *> Sequential access (a sequential file, a relative file): OUTPUT
      *> and EXTEND give 00, INPUT and I-O give 48. Random or dynamic
      *> access (relative dynamic, indexed random): OUTPUT and I-O give
      *> 00, INPUT gives 48. Each line fails if the open-mode check uses
      *> the wrong table for the access mode (e.g. I-O admitted on a
      *> sequential-access relative file) or a wrong status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "g2wr02s.tmp" ORGANIZATION SEQUENTIAL
               FILE STATUS IS FS.
           SELECT RSF ASSIGN TO "g2wr02r.tmp" ORGANIZATION RELATIVE
               ACCESS MODE IS SEQUENTIAL FILE STATUS IS FS.
           SELECT RDF ASSIGN TO "g2wr02d.tmp" ORGANIZATION RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT IXF ASSIGN TO "g2wr02i.tmp" ORGANIZATION INDEXED
               ACCESS MODE IS RANDOM RECORD KEY IS IK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SR PIC X(4).
       FD RSF.
       01 RSR PIC X(4).
       FD RDF.
       01 RDR PIC X(4).
       FD IXF.
       01 IXR.
          05 IK PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AAAA" TO SR
           OPEN OUTPUT SF WRITE SR DISPLAY "SEQ-OUTPUT " FS CLOSE SF
           OPEN INPUT SF WRITE SR DISPLAY "SEQ-INPUT " FS CLOSE SF
           OPEN EXTEND SF WRITE SR DISPLAY "SEQ-EXTEND " FS CLOSE SF
           OPEN I-O SF WRITE SR DISPLAY "SEQ-I-O " FS CLOSE SF
           MOVE "BBBB" TO RSR
           OPEN OUTPUT RSF WRITE RSR DISPLAY "RELSEQ-OUTPUT " FS
           CLOSE RSF
           OPEN I-O RSF WRITE RSR DISPLAY "RELSEQ-I-O " FS CLOSE RSF
           MOVE "CCCC" TO RDR
           OPEN OUTPUT RDF MOVE 1 TO RK WRITE RDR
           DISPLAY "RELDYN-OUTPUT " FS CLOSE RDF
           OPEN I-O RDF MOVE 2 TO RK WRITE RDR
           DISPLAY "RELDYN-I-O " FS CLOSE RDF
           OPEN INPUT RDF MOVE 3 TO RK WRITE RDR
           DISPLAY "RELDYN-INPUT " FS CLOSE RDF
           OPEN OUTPUT IXF MOVE "K001" TO IK WRITE IXR
           DISPLAY "IDXRND-OUTPUT " FS CLOSE IXF
           OPEN I-O IXF MOVE "K002" TO IK WRITE IXR
           DISPLAY "IDXRND-I-O " FS CLOSE IXF
           OPEN INPUT IXF MOVE "K003" TO IK WRITE IXR
           DISPLAY "IDXRND-INPUT " FS CLOSE IXF
           GOBACK.
       END PROGRAM G2WR02.
      *>--- test
      *> id: g2_write_sequential_successor
      *> rules: [2002-GR-14.8.47.3-16, 2002-GR-14.8.47.3-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR16 - "The successor relationship of a
      *> sequential file is established by the order of execution of
      *> WRITE statements when the physical file is created. The
      *> relationship does not change except when records are added to
      *> the end of a physical file." The file is created by writing
      *> C1, A2, B3 (not in collating order): reading it back yields
      *> exactly that order (lines CRE-n).
      *> §2002:14.8.47.3 GR17 - with open mode extend the WRITE adds
      *> records to the end "as though the open mode of the file
      *> connector were output. If there are records in the physical
      *> file, the first record written after the execution of the OPEN
      *> statement with the EXTEND phrase is the successor of the last
      *> record in the physical file." Z4 and Y5 written after OPEN
      *> EXTEND follow B3, in write order, and the three original
      *> records keep their order (lines EXT-n, COUNT=5). A leg fails if
      *> EXTEND overwrites (COUNT=2), prepends, or reorders.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "g2wr03.tmp" ORGANIZATION SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SR PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N  PIC 9 VALUE 0.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SF
           WRITE SR FROM "C1"
           WRITE SR FROM "A2"
           WRITE SR FROM "B3"
           CLOSE SF
           OPEN INPUT SF
           MOVE "N" TO EOF-SW MOVE 0 TO N
           PERFORM UNTIL EOF-SW = "Y"
               READ SF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END ADD 1 TO N DISPLAY "CRE-" N "=" SR
               END-READ
           END-PERFORM
           CLOSE SF
           OPEN EXTEND SF
           WRITE SR FROM "Z4"
           DISPLAY "EXT-WRITE " FS
           WRITE SR FROM "Y5"
           CLOSE SF
           OPEN INPUT SF
           MOVE "N" TO EOF-SW MOVE 0 TO N
           PERFORM UNTIL EOF-SW = "Y"
               READ SF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END ADD 1 TO N DISPLAY "EXT-" N "=" SR
               END-READ
           END-PERFORM
           CLOSE SF
           DISPLAY "COUNT=" N
           GOBACK.
       END PROGRAM G2WR03.
      *>--- test
      *> id: g2_write_shared_extend_order_free
      *> rules: [2002-GR-14.8.47.3-18]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR18 - "If two or more file connectors for a
      *> sequential file add records by sharing the physical file after
      *> opening it in extend mode, the added records follow the records
      *> present in the physical file when it was opened, but are
      *> otherwise in an undefined order." §2002:14.8.47.3 GR11 - each
      *> successful WRITE releases its logical record, so both added
      *> records are in the file.
      *> The file holds SEED when FA and FB open it EXTEND, sharing with
      *> all other. FA writes AAAA and FB writes BBBB. The text fixes:
      *> record 1 is SEED (the added records follow it), records 2..3
      *> are AAAA and BBBB in EITHER order, and there are 3 records.
      *> So the program prints only order-free facts: R1, how many of
      *> records 2..3 are AAAA and how many are BBBB, and the count.
      *> The F- leg uses fixed records, the V- leg RECORD VARYING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR18.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "g2wr18f.tmp" ORGANIZATION SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT FA ASSIGN TO "g2wr18f.tmp" ORGANIZATION SEQUENTIAL
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO "g2wr18f.tmp" ORGANIZATION SEQUENTIAL
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
           SELECT VS ASSIGN TO "g2wr18v.tmp" ORGANIZATION SEQUENTIAL
               FILE STATUS IS ST-S.
           SELECT VA ASSIGN TO "g2wr18v.tmp" ORGANIZATION SEQUENTIAL
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS ST-A.
           SELECT VB ASSIGN TO "g2wr18v.tmp" ORGANIZATION SEQUENTIAL
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 FS-REC PIC X(4).
       FD FA.
       01 FA-REC PIC X(4).
       FD FB.
       01 FB-REC PIC X(4).
       FD VS RECORD IS VARYING IN SIZE FROM 3 TO 8
              DEPENDING ON V-LEN.
       01 VS-REC PIC X(8).
       FD VA RECORD IS VARYING IN SIZE FROM 3 TO 8
              DEPENDING ON V-LEN.
       01 VA-REC PIC X(8).
       FD VB RECORD IS VARYING IN SIZE FROM 3 TO 8
              DEPENDING ON V-LEN.
       01 VB-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST-S  PIC XX.
       01 ST-A  PIC XX.
       01 ST-B  PIC XX.
       01 V-LEN PIC 9(4).
       01 N     PIC 9.
       01 HAS-A PIC 9.
       01 HAS-B PIC 9.
       01 R1    PIC X(8).
       01 EOF-SW PIC X.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM FIXED-CASE
           PERFORM VARY-CASE
           GOBACK.
       FIXED-CASE.
           OPEN OUTPUT FS
           MOVE "SEED" TO FS-REC
           WRITE FS-REC
           CLOSE FS
           OPEN EXTEND FA
           OPEN EXTEND FB
           DISPLAY "F-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO FA-REC
           WRITE FA-REC
           MOVE "BBBB" TO FB-REC
           WRITE FB-REC
           DISPLAY "F-W A=" ST-A " B=" ST-B
           CLOSE FA
           CLOSE FB
           MOVE 0 TO N HAS-A HAS-B
           OPEN INPUT FS
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
             READ FS AT END MOVE "Y" TO EOF-SW
             NOT AT END
             ADD 1 TO N
             IF N = 1
               MOVE FS-REC TO R1
             ELSE
               IF FS-REC = "AAAA" ADD 1 TO HAS-A END-IF
               IF FS-REC = "BBBB" ADD 1 TO HAS-B END-IF
             END-IF
             END-READ
           END-PERFORM
           CLOSE FS
           DISPLAY "F-R1=" R1(1:4)
           DISPLAY "F-HAS-AAAA=" HAS-A
           DISPLAY "F-HAS-BBBB=" HAS-B
           DISPLAY "F-COUNT=" N.
       VARY-CASE.
           OPEN OUTPUT VS
           MOVE "SEED" TO VS-REC
           MOVE 4 TO V-LEN
           WRITE VS-REC
           CLOSE VS
           OPEN EXTEND VA
           OPEN EXTEND VB
           DISPLAY "V-EXT A=" ST-A " B=" ST-B
           MOVE "AAAA" TO VA-REC
           MOVE 4 TO V-LEN
           WRITE VA-REC
           MOVE "BBBBB" TO VB-REC
           MOVE 5 TO V-LEN
           WRITE VB-REC
           DISPLAY "V-W A=" ST-A " B=" ST-B
           CLOSE VA
           CLOSE VB
           MOVE 0 TO N HAS-A HAS-B
           OPEN INPUT VS
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
             READ VS AT END MOVE "Y" TO EOF-SW
             NOT AT END
             ADD 1 TO N
             IF N = 1
               MOVE VS-REC(1:V-LEN) TO R1
             ELSE
               IF V-LEN = 4 AND VS-REC(1:4) = "AAAA"
                 ADD 1 TO HAS-A
               END-IF
               IF V-LEN = 5 AND VS-REC(1:5) = "BBBBB"
                 ADD 1 TO HAS-B
               END-IF
             END-IF
             END-READ
           END-PERFORM
           CLOSE VS
           DISPLAY "V-R1=" R1(1:4)
           DISPLAY "V-HAS-AAAA=" HAS-A
           DISPLAY "V-HAS-BBBBB=" HAS-B
           DISPLAY "V-COUNT=" N.
       END PROGRAM G2WR18.
      *>--- test
      *> id: g2_write_same_record_area
      *> rules: [2002-GR-14.8.47.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR2 - the record released by a WRITE stays
      *>   available in the record area of a file named in a SAME
      *>   RECORD AREA clause, as a record of that file AND of every
      *>   other file of the same clause.
      *>   cite.py --check "§2002:14.8.47.3 GR2" "is no longer available
      *>   in the record area unless the file-name associated with
      *>   record-name-1 is specified in a SAME RECORD AREA clause" ->
      *>     OK
      *>   cite.py --check "§2002:14.8.47.3 GR2" "The logical record is
      *>   also available as a record of other files referenced in the
      *>   same SAME RECORD AREA clause" -> OK
      *> Supporting rules, each cite.py --check OK:
      *>   §2002:14.8.47.3 GR3 "MOVE literal-1 TO record-name-1" - WRITE
      *>     record-name-1 FROM is the MOVE, then the WRITE.
      *>   §2002:14.8.47.3 GR5 "where implicit-record-1 refers to the
      *>     record area for file-name-1" - WRITE FILE writes through
      *>     the
      *>     record area of file-name-1, so GR2 reaches it too.
      *>   §2002:14.8.47.3 GR6 "the information in the area referenced
      *>     by identifier-1 is available".
      *> DERIVATION. F1, F2 and F3 share one record area (SAME RECORD
      *> AREA FOR F1 F2 F3), all open OUTPUT; R1 is X(8), R2 is 4|4,
      *> R3 is 3|3|2 over the same eight positions.
      *>   W1 MOVE "ABCDEFGH" TO R1, WRITE R1: GR2, still available as
      *>      R1, as R2 and as R3       -> R1 [ABCDEFGH] R2 ABCD|EFGH
      *>                                   R3 ABC|DEF|GH
      *>   W2 WRITE R2 FROM WS-SRC ("12345678"): GR3 moves it to R2,
      *>      GR2 keeps it visible as R1 and R3; GR6 keeps WS-SRC
      *>                                -> R1 [12345678] R3 123|456|78
      *>                                   SRC 12345678
      *>   W3 WRITE R3 FROM "XY" (FROM literal-1, a 2002 form): GR3 is
      *>      MOVE "XY" TO R3, a group receiver, so "XY" and six
      *>      spaces; GR2 shows it as R1 and R2
      *>                                -> R1 [XY      ] R2 XY  |
      *>   W4 WRITE FILE F2 FROM "QRSTUVWX": GR5 writes F2's record
      *>     area,
      *>      a file of the clause, so GR2 shows it as R1 and R3
      *>                                -> R1 [QRSTUVWX] R3 QRS|TUV|WX
      *> Each leg fails if the WRITE clears or reallocates the shared
      *> area, if the peers do not alias one storage area, or if the
      *> FROM / FILE paths move through a private buffer.
      *> The "no longer available" half of GR2 (a file not in the
      *> clause) leaves the area undefined and is not pinned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WSRA01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2wsra1.dat".
           SELECT F2 ASSIGN TO "g2wsra2.dat".
           SELECT F3 ASSIGN TO "g2wsra3.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2 F3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       FD F2.
       01 R2.
           05 R2-A PIC X(4).
           05 R2-B PIC X(4).
       FD F3.
       01 R3.
           05 R3-A PIC X(3).
           05 R3-B PIC X(3).
           05 R3-C PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(8) VALUE "12345678".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1 F2 F3
           MOVE "ABCDEFGH" TO R1
           WRITE R1
           DISPLAY "W1 R1 [" R1 "]"
           DISPLAY "W1 R2 " R2-A "|" R2-B
           DISPLAY "W1 R3 " R3-A "|" R3-B "|" R3-C
           WRITE R2 FROM WS-SRC
           DISPLAY "W2 R1 [" R1 "]"
           DISPLAY "W2 R3 " R3-A "|" R3-B "|" R3-C
           DISPLAY "W2 SRC " WS-SRC
           WRITE R3 FROM "XY"
           DISPLAY "W3 R1 [" R1 "]"
           DISPLAY "W3 R2 " R2-A "|" R2-B "|"
           WRITE FILE F2 FROM "QRSTUVWX"
           DISPLAY "W4 R1 [" R1 "]"
           DISPLAY "W4 R3 " R3-A "|" R3-B "|" R3-C
           CLOSE F1 F2 F3
           GOBACK.
       END PROGRAM G2WSRA01.
      *>--- test
      *> id: g2_write_linage_end_of_page
      *> rules: [2002-GR-14.8.47.3-22]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR22 - the end-of-page condition of a WRITE to
      *>     a
      *>   LINAGE file: a) page overflow, with AFTER specified, AFTER
      *>   implied and BEFORE, each repositioning to the first line of
      *>   the next logical page; b) printing or spacing in the footing
      *>   area. Each cite.py --check OK:
      *>   §2002:14.8.47.3 GR22 "an end-of-page condition occurs when
      *>     the
      *>     lines written by a WRITE statement do not fit within the
      *>     current page body"
      *>   §2002:14.8.47.3 GR22a "If the BEFORE phrase is specified, the
      *>     logical record is presented and the device is repositioned"
      *>   §2002:14.8.47.3 GR22b "causes printing or spacing within the
      *>     footing area of a page body"
      *>   §2002:14.8.47.3 GR21 "automatic advancing shall be provided
      *>     by
      *>     the implementor to act as if the user has specified AFTER
      *>     ADVANCING 1 LINE"
      *>   §2002:13.16.32.3 GR3 "The footing area is the area of the
      *>     page
      *>     body between the footing start and the page size,
      *>     inclusive"
      *>   §2002:13.16.32.3 GR7 "is automatically set to one at the
      *>     time an
      *>     OPEN statement with the OUTPUT phrase is executed" and "is
      *>     automatically reset to one when the device is repositioned
      *>     to
      *>     the first line"; GR7c "the LINAGE-COUNTER is incremented by
      *>     the value one" (no ADVANCING phrase), and by the ADVANCING
      *>     integer otherwise.
      *> DERIVATION (LC = LINAGE-COUNTER after the WRITE; every WRITE
      *>     has
      *> both AT and NOT AT END-OF-PAGE; NOT = the NOT AT imperative
      *>     ran).
      *> No write lands on the line equal
      *> to the page size, so the PB686 boundary determination is not
      *> reached: every overflow below spaces past the page size.
      *>   FA: LINAGE 3, no footing (GR1: overflow is its only EOP).
      *>     OPEN                      -> FA OPEN LC=001
      *>     A1 AFTER 1 (line 2 fits)  -> A1 NOT LC=002
      *>     A2 AFTER 5 (line 7 > 3): a), AFTER specified, record on the
      *>        first line of the next page -> A2 EOP LC=001
      *>     A3 no ADVANCING = AFTER 1 -> A3 NOT LC=002
      *>     A4 BEFORE 4: presented on line 2, then 6 > 3: a), BEFORE,
      *>        repositioned to the next page   -> A4 EOP LC=001
      *>   FC: LINAGE 1. C1 no ADVANCING (implied AFTER 1) from line 1:
      *>     line 2 > 1, a) with AFTER implied  -> C1 EOP LC=001
      *>   FB: LINAGE 5 FOOTING 3 (footing area lines 3..5).
      *>     B1 AFTER 1 -> line 2, before the footing -> B1 NOT LC=002
      *>     B2 AFTER 1 -> line 3, in the footing: b), no repositioning
      *>                                      -> B2 EOP LC=003
      *>     B3 AFTER 1 -> line 4, b)          -> B3 EOP LC=004
      *>     B4 AFTER 3 -> line 7 > 5, a)      -> B4 EOP LC=001
      *>     B5 BEFORE 2 from line 1: spacing to line 3, within the
      *>        footing area, b)               -> B5 EOP LC=003
      *> Each leg fails if EOP is raised off the page body, missed on
      *> overflow or in the footing, or the counter is not reset to one
      *>     by
      *> the reposition of a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WEOP01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "g2weopa.prt".
           SELECT FB ASSIGN TO "g2weopb.prt".
           SELECT FC ASSIGN TO "g2weopc.prt".
       DATA DIVISION.
       FILE SECTION.
       FD FA LINAGE IS 3 LINES.
       01 A-REC PIC X(4).
       FD FB LINAGE IS 5 LINES WITH FOOTING AT 3.
       01 B-REC PIC X(4).
       FD FC LINAGE IS 1 LINES.
       01 C-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 LC PIC 9(3).
       01 EV PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA FB FC
           MOVE LINAGE-COUNTER OF FA TO LC
           DISPLAY "FA OPEN LC=" LC
           MOVE "A1A1" TO A-REC
           WRITE A-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FA TO LC
           DISPLAY "A1 " EV " LC=" LC
           MOVE "A2A2" TO A-REC
           WRITE A-REC AFTER ADVANCING 5 LINES
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FA TO LC
           DISPLAY "A2 " EV " LC=" LC
           MOVE "A3A3" TO A-REC
           WRITE A-REC
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FA TO LC
           DISPLAY "A3 " EV " LC=" LC
           MOVE "A4A4" TO A-REC
           WRITE A-REC BEFORE ADVANCING 4 LINES
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FA TO LC
           DISPLAY "A4 " EV " LC=" LC
           MOVE "C1C1" TO C-REC
           WRITE C-REC
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FC TO LC
           DISPLAY "C1 " EV " LC=" LC
           MOVE "B1B1" TO B-REC
           WRITE B-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FB TO LC
           DISPLAY "B1 " EV " LC=" LC
           MOVE "B2B2" TO B-REC
           WRITE B-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FB TO LC
           DISPLAY "B2 " EV " LC=" LC
           MOVE "B3B3" TO B-REC
           WRITE B-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FB TO LC
           DISPLAY "B3 " EV " LC=" LC
           MOVE "B4B4" TO B-REC
           WRITE B-REC AFTER ADVANCING 3 LINES
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FB TO LC
           DISPLAY "B4 " EV " LC=" LC
           MOVE "B5B5" TO B-REC
           WRITE B-REC BEFORE ADVANCING 2 LINES
               AT END-OF-PAGE MOVE "EOP" TO EV
               NOT AT END-OF-PAGE MOVE "NOT" TO EV
           END-WRITE
           MOVE LINAGE-COUNTER OF FB TO LC
           DISPLAY "B5 " EV " LC=" LC
           CLOSE FA FB FC
           GOBACK.
       END PROGRAM G2WEOP01.
      *>--- test
      *> id: g2_write_relative_extend_key
      *> rules: [2002-GR-14.8.47.3-26]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR26 - WRITE to a relative file opened EXTEND:
      *>   the first record gets the highest existing relative record
      *>   number plus one, the next ones consecutive numbers, and each
      *>   number is moved into the RELATIVE KEY item of the write file,
      *>   both through record-name-1 and through FILE file-name-1.
      *>   Each cite.py --check OK:
      *>   §2002:14.8.47.3 GR26 "The first record released to the
      *>     operating environment has a relative record number one
      *>     greater than the highest relative record number existing in
      *>     the file"
      *>   §2002:14.8.47.3 GR26 "Subsequent records released to the
      *>     operating environment have consecutively higher relative
      *>     record numbers"
      *>   §2002:14.8.47.3 GR26 "If the RELATIVE KEY clause is specified
      *>     for file-name-1 or the file-name associated with
      *>     record-name-1"
      *>   §2002:14.8.47.3 GR26 "the relative record number of the record
      *>     being released is moved into the relative key data item by
      *>     the operating environment during execution of the WRITE
      *>     statement according to the rules for the MOVE statement"
      *>   §2002:14.8.26.2 SR2 "The EXTEND phrase shall be specified only
      *>     if the access mode of the file connector referenced by
      *>     file-name-1 is sequential" - so FX is ACCESS SEQUENTIAL.
      *> DERIVATION. FR (random) writes records 2 and 5 only, so the
      *> highest existing relative record number is 5 and 1, 3, 4 are
      *> empty. FX (sequential, RELATIVE KEY RK2 PIC 9(3)) is the same
      *> physical file opened EXTEND:
      *>   E1 WRITE X-REC "EXT6" (record-name-1), RK2 preset 0
      *>        5 + 1                          -> E1 00 RK2=006
      *>   E2 WRITE FILE FX FROM "EXT7", RK2 preset 999: file-name-1;
      *>        the number replaces the preset  -> E2 00 RK2=007
      *>   E3 WRITE X-REC "EXT8"                -> E3 00 RK2=008
      *> A sequential read back lists the records in relative record
      *> number order (the read sets RK2 too):
      *>   R 002 REC2 / R 005 REC5 / R 006 EXT6 / R 007 EXT7 /
      *>   R 008 EXT8, then END.
      *> Each leg fails if extend numbering counts records rather than
      *> starting after the highest number (it would give 003), if the
      *> FILE form skips the key move (999 would stay), or if the
      *> numbers are not consecutive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WREX01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "g2wrex.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK1 FILE STATUS IS FS.
           SELECT FX ASSIGN TO "g2wrex.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK2 FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 R-REC PIC X(4).
       FD FX.
       01 X-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK1 PIC 9(3).
       01 RK2 PIC 9(3).
       01 FS  PIC XX.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT FR
           MOVE 2 TO RK1
           MOVE "REC2" TO R-REC
           WRITE R-REC
           MOVE 5 TO RK1
           MOVE "REC5" TO R-REC
           WRITE R-REC
           CLOSE FR
           OPEN EXTEND FX
           DISPLAY "OPEN " FS
           MOVE 0 TO RK2
           MOVE "EXT6" TO X-REC
           WRITE X-REC
           DISPLAY "E1 " FS " RK2=" RK2
           MOVE 999 TO RK2
           WRITE FILE FX FROM "EXT7"
           DISPLAY "E2 " FS " RK2=" RK2
           MOVE "EXT8" TO X-REC
           WRITE X-REC
           DISPLAY "E3 " FS " RK2=" RK2
           CLOSE FX
           OPEN INPUT FX
           PERFORM UNTIL EOF-SW = "Y"
               READ FX NEXT RECORD
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "R " RK2 " " X-REC
               END-READ
           END-PERFORM
           DISPLAY "END"
           CLOSE FX
           GOBACK.
       END PROGRAM G2WREX01.
      *>--- test
      *> id: g2_write_relative_io_insert
      *> rules: [2002-GR-14.8.47.3-28]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR28 - "When a relative file is opened in the
      *> I-O mode and the access mode is random or dynamic, records are
      *> to be inserted in the associated file. Prior to the execution
      *> of the WRITE statement, the value of the relative key data item
      *> shall be initialized by the runtime element with the relative
      *> record number to be associated with the record that is to be
      *> written. That record is then released to the operating
      *> environment by the execution of the WRITE statement."
      *> The file holds record 3 only. RRF (ACCESS RANDOM) opened I-O
      *> inserts record 1; DRF (ACCESS DYNAMIC, the same physical file)
      *> opened I-O inserts record 5. Each insert lands at the number
      *> the program put in the relative key, and record 3 survives:
      *> random reads of 1..5 find 1, 3, 5 and no record at 2 and 4
      *> (status 23). A leg fails if I-O mode WRITE is refused, appends
      *> at the next slot instead of the key's number, or loses 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RRF ASSIGN TO "g2wr04.tmp" ORGANIZATION RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK
               FILE STATUS IS FS.
           SELECT DRF ASSIGN TO "g2wr04.tmp" ORGANIZATION RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS DK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RRF.
       01 RR PIC X(4).
       FD DRF.
       01 DR PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(4).
       01 DK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RRF
           MOVE 3 TO RK
           WRITE RR FROM "CCCC"
           DISPLAY "SEED-3 " FS
           CLOSE RRF
           OPEN I-O RRF
           MOVE 1 TO RK
           WRITE RR FROM "AAAA"
           DISPLAY "RANDOM-IO-1 " FS
           CLOSE RRF
           OPEN I-O DRF
           MOVE 5 TO DK
           WRITE DR FROM "EEEE"
           DISPLAY "DYNAMIC-IO-5 " FS
           CLOSE DRF
           OPEN INPUT RRF
           PERFORM VARYING RK FROM 1 BY 1 UNTIL RK > 5
               MOVE SPACES TO RR
               READ RRF
                   INVALID KEY DISPLAY "READ-" RK " " FS
                   NOT INVALID KEY DISPLAY "READ-" RK " " FS " " RR
               END-READ
           END-PERFORM
           CLOSE RRF
           GOBACK.
       END PROGRAM G2WR04.
      *>--- test
      *> id: g2_write_indexed_keys
      *> rules: [2002-GR-14.8.47.3-30, 2002-GR-14.8.47.3-32]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR30 - "Successful execution of a WRITE
      *> statement causes the content of the record area to be released.
      *> The operating environment utilizes the contents of the record
      *> keys in such a way that subsequent access of the record may be
      *> made based upon any of these specified record keys." Three
      *> records written (any order, dynamic access: GR35) are found by
      *> the prime key and by the alternate key, randomly (RND-*) and
      *> sequentially in each key's order (PRI-n, ALT-n).
      *> §2002:14.8.47.3 GR32 - "The value of the prime record key shall
      *> not be equal to the value of the prime record key of any record
      *> existing in the file." A WRITE whose prime key K01 exists fails
      *> with '22' (GR37b) and, by GR13, "the write operation does not
      *> take place": K01 still holds BBBB and alternate B09 is absent
      *> (DUP-WRITE 22, RND-K01, ALT-n, COUNTs of 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g2wr05.tmp" ORGANIZATION INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS XK
               ALTERNATE RECORD KEY IS XA
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD XF.
       01 XR.
          05 XK PIC X(3).
          05 XA PIC X(3).
          05 XD PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N  PIC 9 VALUE 0.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT XF
           WRITE XR FROM "K02B01AAAA"
           DISPLAY "WRITE-K02 " FS
           WRITE XR FROM "K01B03BBBB"
           DISPLAY "WRITE-K01 " FS
           WRITE XR FROM "K03B02CCCC"
           DISPLAY "WRITE-K03 " FS
           WRITE XR FROM "K01B09XXXX"
           DISPLAY "DUP-WRITE " FS
           CLOSE XF
           OPEN INPUT XF
           MOVE "K01" TO XK
           READ XF KEY IS XK
           DISPLAY "RND-K01 " FS " " XR
           MOVE "B02" TO XA
           READ XF KEY IS XA
           DISPLAY "RND-B02 " FS " " XR
           MOVE "B09" TO XA
           READ XF KEY IS XA
               INVALID KEY DISPLAY "RND-B09 " FS
           END-READ
           MOVE LOW-VALUES TO XK
           START XF KEY IS NOT LESS THAN XK
           MOVE "N" TO EOF-SW MOVE 0 TO N
           PERFORM UNTIL EOF-SW = "Y"
               READ XF NEXT RECORD
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END ADD 1 TO N DISPLAY "PRI-" N "=" XR
               END-READ
           END-PERFORM
           DISPLAY "PRI-COUNT=" N
           MOVE LOW-VALUES TO XA
           START XF KEY IS NOT LESS THAN XA
           MOVE "N" TO EOF-SW MOVE 0 TO N
           PERFORM UNTIL EOF-SW = "Y"
               READ XF NEXT RECORD
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END ADD 1 TO N DISPLAY "ALT-" N "=" XR
               END-READ
           END-PERFORM
           DISPLAY "ALT-COUNT=" N
           CLOSE XF
           GOBACK.
       END PROGRAM G2WR05.
      *>--- test
      *> id: g2_write_random_lock_phrase_automatic_neg
      *> rules: [2002-SR-14.8.47.2-21]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR21 - "If automatic locking has been specified
      *> for the write file, neither the WITH LOCK phrase nor the WITH NO
      *> LOCK phrase shall be specified." LOCK MODE IS AUTOMATIC with a
      *> Format 2 WRITE ... WITH LOCK (and WITH NO LOCK): refused at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR21X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "g2wr21x.tmp" ORGANIZATION RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK
               LOCK MODE IS AUTOMATIC FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 R-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(4).
       01 N  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RLF
           MOVE 1 TO RK
           MOVE "AAAA" TO R-REC
           WRITE R-REC WITH LOCK
               INVALID KEY DISPLAY "W1 INVALID"
               NOT INVALID KEY ADD 1 TO N
           END-WRITE
           DISPLAY "W1 " FS
           MOVE 2 TO RK
           MOVE "BBBB" TO R-REC
           WRITE R-REC WITH NO LOCK
               INVALID KEY DISPLAY "W2 INVALID"
               NOT INVALID KEY ADD 1 TO N
           END-WRITE
           DISPLAY "W2 " FS " N=" N
           CLOSE RLF
           OPEN INPUT RLF
           MOVE 1 TO RK
           READ RLF INVALID KEY DISPLAY "R1 INVALID" END-READ
           DISPLAY "R1 " FS " " R-REC
           MOVE 2 TO RK
           READ RLF INVALID KEY DISPLAY "R2 INVALID" END-READ
           DISPLAY "R2 " FS " " R-REC
           CLOSE RLF
           STOP RUN.
      *>--- test
      *> id: g2_write_random_lock_phrase_manual
      *> rules: [2002-SR-14.8.47.2-21]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR21 - "If automatic locking has been specified
      *> for the write file, neither the WITH LOCK phrase nor the WITH NO
      *> LOCK phrase shall be specified." The converse leg: with LOCK MODE
      *> IS MANUAL both phrases are legal in Format 2 (random), placed
      *> after the retry position and before INVALID KEY (§2002:14.8.47.1
      *> Format 2). Both WRITEs succeed (status 00, NOT INVALID KEY) and
      *> both records read back. The AUTOMATIC twin is
      *> g2_write_random_lock_phrase_automatic_neg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR21R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "g2wr21r.tmp" ORGANIZATION RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK
               LOCK MODE IS MANUAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 R-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(4).
       01 N  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RLF
           MOVE 1 TO RK
           MOVE "AAAA" TO R-REC
           WRITE R-REC WITH LOCK
               INVALID KEY DISPLAY "W1 INVALID"
               NOT INVALID KEY ADD 1 TO N
           END-WRITE
           DISPLAY "W1 " FS
           MOVE 2 TO RK
           MOVE "BBBB" TO R-REC
           WRITE R-REC WITH NO LOCK
               INVALID KEY DISPLAY "W2 INVALID"
               NOT INVALID KEY ADD 1 TO N
           END-WRITE
           DISPLAY "W2 " FS " N=" N
           CLOSE RLF
           OPEN INPUT RLF
           MOVE 1 TO RK
           READ RLF INVALID KEY DISPLAY "R1 INVALID" END-READ
           DISPLAY "R1 " FS " " R-REC
           MOVE 2 TO RK
           READ RLF INVALID KEY DISPLAY "R2 INVALID" END-READ
           DISPLAY "R2 " FS " " R-REC
           CLOSE RLF
           GOBACK.
       END PROGRAM G2WR21R.
      *>--- test
      *> id: g2_write_sequential_lock_phrase_automatic_neg
      *> rules: [2002-SR-14.8.47.2-21]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR21 - "If automatic locking has been specified
      *> for the write file, neither the WITH LOCK phrase nor the WITH NO
      *> LOCK phrase shall be specified." The MANUAL control
      *> g2_write_sequential_lock_phrase_manual with LOCK MODE IS
      *> AUTOMATIC: the Format 1 WRITE ... WITH LOCK, written in the 2002
      *> order, is refused at 2002 by SR21 (COBOL5993), not by the parser.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR21T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "g2wr21t.prt" ORGANIZATION SEQUENTIAL
               LOCK MODE IS AUTOMATIC FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 5 LINES.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT LPF
           MOVE "AAAA" TO P-REC
           WRITE P-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE ADD 1 TO N
               NOT AT END-OF-PAGE ADD 2 TO N
               WITH LOCK
           END-WRITE
           DISPLAY "W " FS " N=" N
           CLOSE LPF
           STOP RUN.
      *>--- test
      *> id: g2_write_sequential_lock_phrase_manual
      *> rules: [2002-SR-14.8.47.2-21]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR21 - "If automatic locking has been specified
      *> for the write file, neither the WITH LOCK phrase nor the WITH NO
      *> LOCK phrase shall be specified." The converse leg on Format 1
      *> (sequential), the phrases in the 2002 order (§2002:14.8.47.1:
      *> END-OF-PAGE phrases, then WITH LOCK; kb/Work PB5620): LOCK MODE
      *> IS MANUAL, so WITH LOCK is legal and the statement compiles.
      *> Line 2 of a 5-line page body fits, so no end-of-page condition
      *> occurs and §2002:14.8.47.3 GR24 "control is transferred to
      *> imperative-statement-2": N=2, status 00. Fails if the 2002 order
      *> does not parse or if SR21 is applied to a MANUAL file. The
      *> AUTOMATIC twin is g2_write_sequential_lock_phrase_automatic_neg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2WR21S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "g2wr21s.prt" ORGANIZATION SEQUENTIAL
               LOCK MODE IS MANUAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 5 LINES.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT LPF
           MOVE "AAAA" TO P-REC
           WRITE P-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE ADD 1 TO N
               NOT AT END-OF-PAGE ADD 2 TO N
               WITH LOCK
           END-WRITE
           DISPLAY "W " FS " N=" N
           CLOSE LPF
           GOBACK.
       END PROGRAM G2WR21S.
