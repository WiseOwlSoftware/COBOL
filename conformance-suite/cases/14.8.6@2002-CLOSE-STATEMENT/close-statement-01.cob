      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2clo08_lock_status_open_mode
      *> rules: [2002-FMT-14.8.6.1, 2002-GR-14.8.6.3-3, 2002-GR-14.8.6.3-4, 2002-GR-14.8.6.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.6.1 -- the 2002 general format, rendered from PDF
      *> page 450: CLOSE {file-name-1 [{REEL|UNIT} [FOR REMOVAL] |
      *> WITH {NO REWIND|LOCK}]}... ; WITH LOCK is the 2002 alternative
      *> later editions removed. The one CLOSE at MULTI writes all four
      *> alternatives in one statement (§2002:14.8.6.3 GR10: as if
      *> separate CLOSEs, in order). WITH and FOR are optional words
      *> (not underlined on p450), so the program also writes the forms
      *> without them: UNIT REMOVAL at MULTI, CLOSE S2 LOCK and
      *> CLOSE S3 NO REWIND at SECOND.
      *> §2002:14.8.6.3 GR3, table 15, with DOC-A.1-24's placement: the
      *> sequential files are (a) Non-unit, the relative file (d).
      *>   (a) CLOSE REEL FOR REMOVAL, CLOSE UNIT = f, non-unit media:
      *>   "The file remains in the open mode, the file position
      *>   indicator is unchanged" -- the later WRITE to S1 is 00 and
      *>   the file holds both records; status 07 (§2002:9.1.12.1 5).
      *>   (a) CLOSE WITH NO REWIND = c,h: closed as a plain CLOSE, 07.
      *>   (d) CLOSE = c: 00, the OPEN I-O after it 00.
      *>   (d) and (a) CLOSE WITH LOCK = c,e: closed (00) and "shall not
      *>   be opened again during the execution of this run unit": the
      *>   OPEN after it is 38 (§2002:9.1.12.5 6).
      *> §2002:14.8.6.3 GR4 -- each CLOSE updates the I-O status: every
      *>   status is set to XX before each CLOSE line, so an untouched
      *>   status prints XX.
      *> §2002:14.8.6.3 GR8 -- after a successful CLOSE without the
      *>   UNIT phrase (plain, NO REWIND, LOCK) the connector is "not
      *>   in an open mode": a second CLOSE is 42 (§2002:14.8.6.3 GR1).
      *>   After CLOSE UNIT / REEL FOR REMOVAL it is still open: the
      *>   next CLOSE is 00.
      *> §2002:9.1.12: 38 and 42 are fatal and the implementor decides
      *> whether execution continues; DOC-A.1-103: it continues, each
      *> file having a FILE STATUS clause and EC-I-O checking being off.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLO08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "g2c8s1.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST1.
           SELECT S2 ASSIGN TO "g2c8s2.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST2.
           SELECT S3 ASSIGN TO "g2c8s3.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST3.
           SELECT R1 ASSIGN TO "g2c8r1.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STR.
       DATA DIVISION.
       FILE SECTION.
       FD S1.
       01 S1-REC PIC X(4).
       FD S2.
       01 S2-REC PIC X(4).
       FD S3.
       01 S3-REC PIC X(4).
       FD R1.
       01 R1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 ST3 PIC XX.
       01 STR PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT R1
           MOVE "RRRR" TO R1-REC
           WRITE R1-REC
           MOVE "XX" TO STR
           CLOSE R1
           DISPLAY "R-CLOSE=" STR
           OPEN I-O R1
           DISPLAY "R-REOPEN=" STR
           OPEN OUTPUT S1 S2 S3
           MOVE "AAAA" TO S1-REC
           WRITE S1-REC
           MOVE "BBBB" TO S2-REC
           WRITE S2-REC
           MOVE "CCCC" TO S3-REC
           WRITE S3-REC
           MOVE "XX" TO ST1 ST2 ST3 STR
           CLOSE S1 REEL FOR REMOVAL S2 UNIT REMOVAL S3 WITH NO REWIND
                 R1 WITH LOCK
           DISPLAY "MULTI=" ST1 " " ST2 " " ST3 " " STR
           MOVE "DDDD" TO S1-REC
           WRITE S1-REC
           DISPLAY "S1-WRITE=" ST1
           MOVE "XX" TO ST1 ST2 ST3 STR
           CLOSE S1
           CLOSE S2 LOCK
           CLOSE S3 NO REWIND
           CLOSE R1
           DISPLAY "SECOND=" ST1 " " ST2 " " ST3 " " STR
           OPEN INPUT S1
           READ S1 AT END CONTINUE END-READ
           DISPLAY "S1-R1=" ST1 " " S1-REC
           READ S1 AT END CONTINUE END-READ
           DISPLAY "S1-R2=" ST1 " " S1-REC
           READ S1 AT END CONTINUE END-READ
           DISPLAY "S1-R3=" ST1
           MOVE "XX" TO ST1
           CLOSE S1
           DISPLAY "S1-CLOSE=" ST1
           OPEN INPUT S2
           DISPLAY "S2-REOPEN=" ST2
           MOVE "XX" TO ST2
           CLOSE S2
           DISPLAY "S2-CLOSE=" ST2
           OPEN INPUT S3
           DISPLAY "S3-REOPEN=" ST3
           READ S3 AT END CONTINUE END-READ
           DISPLAY "S3-R1=" ST3 " " S3-REC
           MOVE "XX" TO ST3
           CLOSE S3 WITH LOCK
           DISPLAY "S3-LOCK=" ST3
           OPEN EXTEND S3
           DISPLAY "S3-RELOCKED=" ST3
           OPEN INPUT R1
           DISPLAY "R-RELOCKED=" STR
           GOBACK.
       END PROGRAM G2CLO08.
      *>--- test
      *> id: g2clo01_not_open_every_form
      *> rules: [2002-GR-14.8.6.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR1 -- "The file connector referenced by
      *> file-name-1 shall be open. If the file connector is not open,
      *> the CLOSE statement is unsuccessful and the I-O status
      *> indicator for the file connector is set to '42'." (§2002:9.1.12.6
      *> 42: "A CLOSE or UNLOCK statement is attempted for a file
      *> connector that is not in an open mode.") The rule holds for
      *> every alternative of the 2002 general format, including WITH
      *> LOCK, which later editions removed. §2002:14.8.6.2 SR2: REEL
      *> and UNIT are equivalent. §2002:9.1.12: a 42 status is fatal
      *> and the implementor decides whether execution continues;
      *> DOC-A.1-103: it continues, because the file has a FILE STATUS
      *> clause and EC-I-O checking is not enabled.
      *>   S never opened: CLOSE, WITH NO REWIND, REEL, UNIT FOR REMOVAL,
      *>   WITH LOCK                                 C1..C5 = 42
      *>   T opened, CLOSE T WITH LOCK succeeds        C6=00
      *>   (§2002:14.8.6.3 GR8: no longer in an open mode), so
      *>   CLOSE T WITH LOCK and CLOSE T are unsuccessful C7=42 C8=42
      *> ST is set to XX before each CLOSE so every value is fresh.
      *> Fails if any not-open CLOSE form reports other than 42, or the
      *> successful CLOSE WITH LOCK leaves T in an open mode.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2L1M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2l1s.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
           SELECT T ASSIGN TO "g2l1t.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       FD T.
       01 T-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "XX" TO ST
           CLOSE S
           DISPLAY "C1=" ST
           MOVE "XX" TO ST
           CLOSE S WITH NO REWIND
           DISPLAY "C2=" ST
           MOVE "XX" TO ST
           CLOSE S REEL
           DISPLAY "C3=" ST
           MOVE "XX" TO ST
           CLOSE S UNIT FOR REMOVAL
           DISPLAY "C4=" ST
           MOVE "XX" TO ST
           CLOSE S WITH LOCK
           DISPLAY "C5=" ST
           OPEN OUTPUT T
           MOVE "TTTT" TO T-REC
           WRITE T-REC
           MOVE "XX" TO ST
           CLOSE T WITH LOCK
           DISPLAY "C6=" ST
           MOVE "XX" TO ST
           CLOSE T WITH LOCK
           DISPLAY "C7=" ST
           MOVE "XX" TO ST
           CLOSE T
           DISPLAY "C8=" ST
           GOBACK.
       END PROGRAM G2L1M.
      *>--- test
      *> id: g2clo04_multi_file_with_lock
      *> rules: [2002-GR-14.8.6.3-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR10 -- a multi-file CLOSE is "the same as if a
      *> separate CLOSE statement had been written for each file-name-1
      *> in the same order", and after a declarative's RESUME ... NEXT
      *> STATEMENT "processing resumes at the next implicit CLOSE
      *> statement, if any". Written with WITH LOCK, a 2002 alternative
      *> later editions removed, so each implicit CLOSE carries its own
      *> file-name's phrase.
      *> (i) CLOSE F1 WITH LOCK F2 WITH LOCK F3 WITH LOCK, F2 never
      *>   opened: F2's implicit CLOSE is unsuccessful, 42 (GR1), and
      *>   §2002:14.8.45.3 GR6 runs its USE procedure "upon the
      *>   unsuccessful execution of an input-output operation":
      *>   D2=42; RESUME AT NEXT STATEMENT goes on to F3's CLOSE.
      *>   ST1=00 ST2=42 ST3=00; F1 and F3 were each closed with lock,
      *>   so each re-OPEN is 38 (§2002:9.1.12.5).
      *> (ii) CLOSE F4 F5 WITH LOCK: two separate CLOSEs, only the
      *>   second with LOCK: re-OPEN F4 is 00, re-OPEN F5 is 38.
      *> §2002:9.1.12: 38 is fatal and the implementor decides whether
      *> execution continues; DOC-A.1-103: it continues, because each
      *> file has a FILE STATUS clause and EC-I-O checking is not
      *> enabled.
      *> Fails if F3 is skipped after the declarative (ST3 stays XX,
      *> RE3 not 38), or a LOCK phrase spreads to or is lost from a
      *> neighbouring file-name (RE4=38 or RE5=00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2L4M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2l4a.dat" FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "g2l4b.dat" FILE STATUS IS ST2.
           SELECT F3 ASSIGN TO "g2l4c.dat" FILE STATUS IS ST3.
           SELECT F4 ASSIGN TO "g2l4d.dat" FILE STATUS IS ST4.
           SELECT F5 ASSIGN TO "g2l4e.dat" FILE STATUS IS ST5.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       FD F3.
       01 R3 PIC X(5).
       FD F4.
       01 R4 PIC X(5).
       FD F5.
       01 R5 PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 ST3 PIC XX.
       01 ST4 PIC XX.
       01 ST5 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-F2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       ERR-F2-P.
           DISPLAY "D2=" ST2
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "AAAAA" TO R1
           WRITE R1
           OPEN OUTPUT F3
           MOVE "CCCCC" TO R3
           WRITE R3
           MOVE "XX" TO ST1 ST2 ST3
           CLOSE F1 WITH LOCK F2 WITH LOCK F3 WITH LOCK
           DISPLAY "ST1=" ST1 " ST2=" ST2 " ST3=" ST3
           OPEN INPUT F1
           DISPLAY "RE1=" ST1
           OPEN INPUT F3
           DISPLAY "RE3=" ST3
           OPEN OUTPUT F4
           OPEN OUTPUT F5
           CLOSE F4 F5 WITH LOCK
           DISPLAY "ST4=" ST4 " ST5=" ST5
           OPEN INPUT F4
           DISPLAY "RE4=" ST4
           OPEN INPUT F5
           DISPLAY "RE5=" ST5
           GOBACK.
       END PROGRAM G2L4M.
      *>--- test
      *> id: g2clo05_categories_by_format
      *> rules: [2002-GR-14.8.6.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR2 -- "all files are divided into the
      *> following categories, where the term 'file' means the
      *> physical file": (a) Non-unit ... (d) "A file with organization
      *> other than sequential, that resides on a mass storage device".
      *> GR3's table 15 gives each 2002 CLOSE format its symbols per
      *> category, including the 2002-only CLOSE WITH LOCK row. The
      *> implementor's placement (DOC-A.1-24): a sequential host file is
      *> (a) Non-unit; a relative or indexed file is (d) by its
      *> organization. Each leg reads one table 15 cell.
      *> (a) CLOSE WITH NO REWIND = c,h: the file IS closed and the
      *>   status is §2002:9.1.12.1 GR5's 07 ("references a physical
      *>   file on a non-reel/unit medium"): A-NOREWIND=07, and the
      *>   re-OPEN succeeds, A-REOPEN=00 (41 if it were still open).
      *> (a) CLOSE UNIT = f, non-unit media: "The file remains in the
      *>   open mode, the file position indicator is unchanged, and no
      *>   action takes place except as specified in general rule 4":
      *>   A-UNIT=07 and the next READ finds no next record,
      *>   A-READ2=10 (00 AAAA if it rewound, 47 if it closed).
      *>   CLOSE REEL FOR REMOVAL (REEL = UNIT, SR2) is the same f:
      *>   A-REMOVAL=07, still open.
      *> (a) CLOSE WITH LOCK = c,e: closed (00) and symbol e "shall not
      *>   be opened again during the execution of this run unit": the
      *>   re-OPEN is 38 (§2002:9.1.12.5 GR6; §2002:14.8.26.3 GR24).
      *> (d) CLOSE = c: 00, re-OPEN 00; CLOSE WITH LOCK = c,e: 00 and
      *>   re-OPEN 38, for an indexed and for a relative file.
      *> §2002:9.1.12: 38 is fatal and the implementor decides whether
      *> execution continues; DOC-A.1-103: it continues, because each
      *> file has a FILE STATUS clause and EC-I-O checking is not
      *> enabled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CL5C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "g2c5s.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SQ-ST.
           SELECT IX ASSIGN TO "g2c5i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS IX-ST.
           SELECT RL ASSIGN TO "g2c5r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RL-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SQ-REC PIC X(4).
       FD IX.
       01 IX-REC.
          05 IX-KEY PIC X(4).
       FD RL.
       01 RL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 SQ-ST PIC XX.
       01 IX-ST PIC XX.
       01 RL-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQ
           MOVE "AAAA" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQ WITH NO REWIND
           DISPLAY "A-NOREWIND=" SQ-ST
           OPEN INPUT SQ
           DISPLAY "A-REOPEN=" SQ-ST
           READ SQ AT END CONTINUE END-READ
           DISPLAY "A-READ1=" SQ-ST " " SQ-REC
           CLOSE SQ UNIT
           DISPLAY "A-UNIT=" SQ-ST
           READ SQ AT END CONTINUE END-READ
           DISPLAY "A-READ2=" SQ-ST
           CLOSE SQ REEL FOR REMOVAL
           DISPLAY "A-REMOVAL=" SQ-ST
           CLOSE SQ WITH LOCK
           DISPLAY "A-LOCK=" SQ-ST
           OPEN INPUT SQ
           DISPLAY "A-RELOCKED=" SQ-ST
           OPEN OUTPUT IX
           MOVE "KKKK" TO IX-KEY
           WRITE IX-REC
           CLOSE IX
           DISPLAY "D-IX-CLOSE=" IX-ST
           OPEN INPUT IX
           DISPLAY "D-IX-REOPEN=" IX-ST
           CLOSE IX WITH LOCK
           DISPLAY "D-IX-LOCK=" IX-ST
           OPEN INPUT IX
           DISPLAY "D-IX-RELOCKED=" IX-ST
           OPEN OUTPUT RL
           MOVE "RRRR" TO RL-REC
           WRITE RL-REC
           CLOSE RL WITH LOCK
           DISPLAY "D-RL-LOCK=" RL-ST
           OPEN I-O RL
           DISPLAY "D-RL-RELOCKED=" RL-ST
           GOBACK.
       END PROGRAM G2CL5C.
      *>--- test
      *> id: g2clo02_lock_active_report
      *> rules: [2002-GR-14.8.6.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
      *> §2002:14.8.6.3 GR5 -- "If any report is in the active state,
      *> the CLOSE statement for that file is completed and the
      *> EC-REPORT-NOT-TERMINATED exception condition is set to exist."
      *> The CLOSE here is CLOSE ... WITH LOCK, a 2002 format
      *> alternative later editions removed. EC-REPORT-NOT-TERMINATED is
      *> NF (§2002:14.5.12.1.5 table 14); checking is on, there is no
      *> declarative, so (§2002:14.5.12.1.3 GR3) "Execution of the
      *> statement continues as specified in the rules for that
      *> statement": the CLOSE completes, status 00 (no I-O error), and
      *> the last exception status names the EC; §2002:15.28.2 RV1: a
      *> 31-character, left-justified upper-case name, space-filled.
      *> "Completed" includes the lock: §2002:9.1.12.5 38, "an OPEN
      *> statement is attempted on a file connector previously closed
      *> with lock", so the re-OPEN is 38. §2002:9.1.12: a 38 status
      *> is fatal and the implementor decides whether execution
      *> continues; DOC-A.1-103: it continues, because RPT has a FILE
      *> STATUS clause and EC-I-O checking is not enabled.
      *>   CLOSE=00 ES=EC-REPORT-NOT-TERMINATED(7 spaces)|
      *>   REOPEN=38
      *> Fails if the CLOSE is abandoned (REOPEN=41 or 00), if the EC is
      *> not raised (ES all spaces), or if the lock is lost (REOPEN=00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2L2M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "g2l2r.rpt"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-ST  PIC XX.
       01 WS-ES  PIC X(31).
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           MOVE "XX" TO WS-ST
           CLOSE RPT WITH LOCK
           MOVE FUNCTION EXCEPTION-STATUS TO WS-ES
           DISPLAY "CLOSE=" WS-ST " ES=" WS-ES "|"
           OPEN OUTPUT RPT
           DISPLAY "REOPEN=" WS-ST
           GOBACK.
       END PROGRAM G2L2M.
      *>--- test
      *> id: g2clo06_absent_optional_lock
      *> rules: [2002-GR-14.8.6.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR6 -- when the file position indicator shows
      *> "that an optional input file is not present, no end-of-file
      *> or unit processing is performed for the file and the file
      *> position indicator and the current volume pointer are
      *> unchanged". Exercised with CLOSE UNIT and with the 2002-only
      *> CLOSE WITH LOCK.
      *> OF1: OPEN INPUT of an absent OPTIONAL file is 05
      *>   (§2002:9.1.12.1 GR4) and sets the indicator to "optional
      *>   input file is not present" (§2002:14.8.26.3 GR11).
      *>   CLOSE OF1 UNIT: no unit processing, the indicator unchanged
      *>   and the file stays open; its status is successful (class 0;
      *>   whether 00 or 07 is not pinned). The next READ still sees the
      *>   not-present indicator: 10 (§2002:14.8.29.3 GR18 b;
      *>   §2002:9.1.12.3 GR1c -- 47 if the CLOSE UNIT had closed
      *>   it.
      *>   CLOSE OF1 WITH LOCK: no end-of-file processing, successful,
      *>   00; the lock still applies (GR3 symbol e), so the re-OPEN is
      *>   38 (§2002:14.8.26.3 GR24).
      *> OF2: the control -- a plain CLOSE of an absent OPTIONAL file,
      *>   00, and the re-OPEN is 05 again (no lock), so RELOCKED=38 is
      *>   the LOCK phrase's doing and not the absent file's.
      *> DOC-A.1-103: execution continues after the 38 because the file
      *> has a FILE STATUS clause and EC-I-O checking is not enabled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CL6O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL OF1 ASSIGN TO "g2c6none1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT OPTIONAL OF2 ASSIGN TO "g2c6none2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD OF1.
       01 R1 PIC X(4).
       FD OF2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT OF1
           DISPLAY "OPEN1=" ST1
           CLOSE OF1 UNIT
           DISPLAY "UNIT-CLASS=" ST1(1:1)
           READ OF1 AT END CONTINUE END-READ
           DISPLAY "READ=" ST1
           CLOSE OF1 WITH LOCK
           DISPLAY "LOCK=" ST1
           OPEN INPUT OF1
           DISPLAY "RELOCKED=" ST1
           OPEN INPUT OF2
           DISPLAY "OPEN2=" ST2
           CLOSE OF2
           DISPLAY "CLOSE2=" ST2
           OPEN INPUT OF2
           DISPLAY "REOPEN2=" ST2
           CLOSE OF2
           GOBACK.
       END PROGRAM G2CL6O.
      *>--- test
      *> id: g2clo03_same_record_area_lock
      *> rules: [2002-GR-14.8.6.3-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR7 -- for a CLOSE without the UNIT phrase, "If
      *> file-name-1 is specified in a SAME RECORD AREA clause, the
      *> record area is available to the runtime element if any of the
      *> file connectors referenced by the other file-names in that SAME
      *> RECORD AREA clause are open." Pinned for plain CLOSE and for
      *> CLOSE ... WITH LOCK (a 2002 alternative later editions removed).
      *> §2002:12.3.6.3 GR2: the shared area holds the record "of the
      *> most recently-read file open in the input mode" and "is
      *> equivalent to an implicit redefinition of the area", so A-REC
      *> and B-REC show one content. After FA is closed while FB is
      *> open the area stays available: it keeps A's record, and a MOVE
      *> into it is seen through both names. Nothing is displayed from
      *> the area once no member is open (GR7: unavailable).
      *>   P-READ=00 A=AAAAAA B=AAAAAA    P-CLOSE=00 A=AAAAAA B=AAAAAA
      *>   P-MOVE A=CCCCCC B=CCCCCC
      *>   L-READ=00 A=AAAAAA B=AAAAAA    L-CLOSE=00 A=AAAAAA B=AAAAAA
      *>   L-MOVE A=DDDDDD B=DDDDDD       L-READB=00 A=BBBBBB B=BBBBBB
      *>   L-CLOSEB=00                    RE-A=38 (§2002:9.1.12.5)
      *> §2002:9.1.12: a 38 status is fatal and the implementor decides
      *> whether execution continues; DOC-A.1-103: it continues,
      *> because FA has a FILE STATUS clause and EC-I-O checking is not
      *> enabled.
      *> Fails if a CLOSE of one member drops the shared area while the
      *> other is open, or WITH LOCK handles the area differently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2L3M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "g2l3a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT FB ASSIGN TO "g2l3b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
       I-O-CONTROL.
           SAME RECORD AREA FOR FA FB.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 A-REC PIC X(6).
       FD FB.
       01 B-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 A-ST PIC XX.
       01 B-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FA
           MOVE "AAAAAA" TO A-REC
           WRITE A-REC
           CLOSE FA
           OPEN OUTPUT FB
           MOVE "BBBBBB" TO B-REC
           WRITE B-REC
           CLOSE FB
           OPEN INPUT FA
           OPEN INPUT FB
           READ FA AT END CONTINUE END-READ
           DISPLAY "P-READ=" A-ST " A=" A-REC " B=" B-REC
           CLOSE FA
           DISPLAY "P-CLOSE=" A-ST " A=" A-REC " B=" B-REC
           MOVE "CCCCCC" TO B-REC
           DISPLAY "P-MOVE A=" A-REC " B=" B-REC
           CLOSE FB
           OPEN INPUT FA
           OPEN INPUT FB
           READ FA AT END CONTINUE END-READ
           DISPLAY "L-READ=" A-ST " A=" A-REC " B=" B-REC
           CLOSE FA WITH LOCK
           DISPLAY "L-CLOSE=" A-ST " A=" A-REC " B=" B-REC
           MOVE "DDDDDD" TO B-REC
           DISPLAY "L-MOVE A=" A-REC " B=" B-REC
           READ FB AT END CONTINUE END-READ
           DISPLAY "L-READB=" B-ST " A=" A-REC " B=" B-REC
           CLOSE FB WITH LOCK
           DISPLAY "L-CLOSEB=" B-ST
           OPEN INPUT FA
           DISPLAY "RE-A=" A-ST
           GOBACK.
       END PROGRAM G2L3M.
      *>--- test
      *> id: g2clo07_with_lock_releases_locks
      *> rules: [2002-GR-14.8.6.3-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR9 -- "The file lock and any record locks
      *> associated with the file connector referenced by file-name-1
      *> are released by the execution of the CLOSE statement." Pinned
      *> for the 2002-only CLOSE WITH LOCK (the plain CLOSE is
      *> cases/14.9.6-CLOSE/pb235_close_unit_locks, accepted at 2002).
      *> WITH LOCK forbids re-opening THIS connector (GR3 symbol e); it
      *> does not keep the file or record locks, which GR9 releases.
      *> Record locks: A and B share the file (SHARING WITH ALL OTHER,
      *> LOCK MODE MANUAL). A's READ WITH LOCK holds record 1, so B's
      *> READ is 51 (§2002:9.1.15: "a record is not accessible to
      *> another file connector"; §2002:9.1.12.7 GR1). CLOSE A WITH
      *> LOCK is 00 and B's next READ is 00 RRRRR; A's re-OPEN is 38.
      *> File lock: X opens SHARING WITH NO OTHER, so Y's OPEN is 61
      *> (§2002:9.1.14 GR1; §2002:9.1.12.8 GR1). CLOSE X WITH
      *> LOCK is 00 and Y's OPEN is now 00. After Y closes, X's re-OPEN
      *> is 38 (§2002:14.8.26.3 GR24) -- tried only once Y is closed,
      *> so 61 cannot also apply.
      *> Fails if WITH LOCK keeps either lock (B-FREED=51, Y-FREED=61)
      *> or loses its own effect (A-RELOCKED or X-RELOCKED not 38).
      *> DOC-A.1-103: execution continues after a 38 because the file
      *> has a FILE STATUS clause and EC-I-O checking is not enabled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CL7K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SEED ASSIGN TO "g2c7r.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SEED-ST.
           SELECT F-A ASSIGN TO "g2c7r.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-B ASSIGN TO "g2c7r.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-X ASSIGN TO "g2c7x.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS X-ST
               SHARING WITH NO OTHER.
           SELECT F-Y ASSIGN TO "g2c7x.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS Y-ST
               SHARING WITH NO OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD F-SEED.
       01 SEED-REC PIC X(5).
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       FD F-X.
       01 X-REC PIC X(5).
       FD F-Y.
       01 Y-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 SEED-ST PIC XX.
       01 A-ST PIC XX.
       01 B-ST PIC XX.
       01 X-ST PIC XX.
       01 Y-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-SEED
           MOVE "RRRRR" TO SEED-REC
           WRITE SEED-REC
           CLOSE F-SEED
           OPEN OUTPUT F-X
           MOVE "XXXXX" TO X-REC
           WRITE X-REC
           CLOSE F-X
           OPEN INPUT F-A
           OPEN INPUT F-B
           READ F-A WITH LOCK AT END CONTINUE END-READ
           DISPLAY "A-LOCKS=" A-ST
           READ F-B AT END CONTINUE END-READ
           DISPLAY "B-BLOCKED=" B-ST
           CLOSE F-A WITH LOCK
           DISPLAY "A-CLOSE-LOCK=" A-ST
           READ F-B AT END CONTINUE END-READ
           DISPLAY "B-FREED=" B-ST " " B-REC
           CLOSE F-B
           OPEN INPUT F-A
           DISPLAY "A-RELOCKED=" A-ST
           OPEN INPUT F-X
           DISPLAY "X-OPEN=" X-ST
           OPEN INPUT F-Y
           DISPLAY "Y-BLOCKED=" Y-ST
           CLOSE F-X WITH LOCK
           DISPLAY "X-CLOSE-LOCK=" X-ST
           OPEN INPUT F-Y
           DISPLAY "Y-FREED=" Y-ST
           CLOSE F-Y
           DISPLAY "Y-CLOSE=" Y-ST
           OPEN INPUT F-X
           DISPLAY "X-RELOCKED=" X-ST
           GOBACK.
       END PROGRAM G2CL7K.
      *>--- test
      *> id: g2clo05_sequential_phrases_non_unit
      *> rules: [2002-SR-14.8.6.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.6.2 SR1 - "The NO REWIND, REEL, and UNIT phrases
      *> may be used only with files that are of sequential
      *> organization": the rule GRANTS the three phrases on a
      *> sequential file, so they are written here and executed.
      *> SF is a disk file, Non-unit (§2002:14.8.6.3 GR2a; DOC-A.1-24).
      *> Table 15, Non-unit column (§2002:14.8.6.3 GR3):
      *>   CLOSE UNIT [FOR REMOVAL] -> f: "Execution of this statement
      *>     is considered successful. The file remains in the open
      *>     mode, the file position indicator is unchanged"
      *>   CLOSE WITH NO REWIND -> c,h: the file is closed, "as if
      *>     none of the optional phrases were present"
      *> and each of the three reports 07 (§2002:9.1.12.1 GR5).
      *>   OUTPUT: O=00 W=00 R=07 W=00 U=07 W=00 N=07
      *>     (WRITE after REEL and after UNIT FOR REMOVAL is 00: open)
      *>   INPUT:  I=00 AAAA 00 U=07 BBBB 00 CCCC 00 E=10 C=00
      *>     (I=00, not 41: NO REWIND closed it; BBBB after CLOSE UNIT:
      *>     the file position indicator is unchanged)
      *> Fails if a granted phrase is refused, if REEL/UNIT closes the
      *> file (WRITE 48, READ 47), or if NO REWIND leaves it open
      *> (OPEN 41).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLS05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "g2clo05.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SR PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS  PIC XX.
       01 S1  PIC XX.
       01 S2  PIC XX.
       01 S3  PIC XX.
       01 S4  PIC XX.
       01 S5  PIC XX.
       01 S6  PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SF
           MOVE FS TO S1
           MOVE "AAAA" TO SR
           WRITE SR
           MOVE FS TO S2
           CLOSE SF REEL
           MOVE FS TO S3
           MOVE "BBBB" TO SR
           WRITE SR
           MOVE FS TO S4
           CLOSE SF UNIT FOR REMOVAL
           MOVE FS TO S5
           MOVE "CCCC" TO SR
           WRITE SR
           MOVE FS TO S6
           CLOSE SF WITH NO REWIND
           DISPLAY "O=" S1 " W=" S2 " R=" S3 " W=" S4 " U=" S5
                   " W=" S6 " N=" FS
           OPEN INPUT SF
           DISPLAY "I=" FS WITH NO ADVANCING
           READ SF
           DISPLAY " " SR " " FS WITH NO ADVANCING
           CLOSE SF UNIT
           DISPLAY " U=" FS WITH NO ADVANCING
           READ SF
           DISPLAY " " SR " " FS WITH NO ADVANCING
           READ SF
           DISPLAY " " SR " " FS WITH NO ADVANCING
           READ SF
           DISPLAY " E=" FS WITH NO ADVANCING
           CLOSE SF
           DISPLAY " C=" FS
           GOBACK.
       END PROGRAM G2CLS05.
      *>--- test
      *> id: g2clo06_phrases_non_sequential_refused
      *> rules: [2002-SR-14.8.6.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.6.2 SR1 - "The NO REWIND, REEL, and UNIT phrases
      *> may be used only with files that are of sequential
      *> organization". RLF is relative and XF indexed, the other two
      *> 2002 organizations: CLOSE RLF REEL, CLOSE XF WITH NO REWIND and
      *> CLOSE RLF UNIT are each refused at their line. (CLOSE XF WITH
      *> LOCK is outside the rule and is the accepted control.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLS06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "g2clo06r.dat" ORGANIZATION RELATIVE.
           SELECT XF ASSIGN TO "g2clo06x.dat" ORGANIZATION INDEXED
               RECORD KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RR PIC X(4).
       FD XF.
       01 XR.
          02 XK PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           CLOSE RLF REEL
           CLOSE XF WITH NO REWIND
           CLOSE RLF UNIT
           CLOSE XF WITH LOCK
           STOP RUN.
