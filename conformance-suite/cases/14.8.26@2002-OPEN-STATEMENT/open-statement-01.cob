      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2opn-format-io-extend-sharing
      *> rules: [2002-FMT-14.8.26.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.26.1 (general format) - the arms the other 2002
      *>   OPEN cases do not write: EXTEND, I-O, SHARING WITH NO OTHER,
      *>   SHARING WITH READ ONLY, two file-names in one group, and two
      *>   groups of different modes in one OPEN. (INPUT, OUTPUT,
      *>   retry-phrase and SHARING WITH ALL OTHER: pb316_open_group_
      *>   scope; WITH NO REWIND: g2002_open_norewind_input_output.)
      *> DERIVATION (2002 text only). A successful OPEN sets the open
      *>   mode named by its keyword (§2002:14.8.26.3 GR2) and I-O
      *>   status 00 (§2002:9.1.12.1); the files exist after O1.
      *>   O1 OPEN OUTPUT SQ IX (GR19: as two OPENs): 00 00; SQ gets
      *>     AAAA, IX gets 1one.
      *>   O2 OPEN EXTEND SHARING WITH NO OTHER SQ: 00; EXTEND
      *>     positions after the last record (GR13), so BBBB follows
      *>     AAAA.
      *>   O3 one OPEN, INPUT SHARING WITH READ ONLY SQ and I-O
      *>     SHARING WITH NO OTHER IX: 00 00. SQ reads AAAA, BBBB, then
      *>     the at end status 10 (§2002:9.1.12.3); IX, open I-O,
      *>     accepts a READ and a REWRITE: 00.
      *>   O4 OPEN I-O SQ: 00 (GR14); READ AAAA, REWRITE CCCC: 00.
      *>   O5 OPEN INPUT SQ IX: CCCC BBBB and 1ONE, the rewritten
      *>     records.
      *> A compiler that refuses a form, opens in the wrong mode,
      *>   drops a group or file, or rewinds on EXTEND fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPNFM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "g2opnfm.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT IX ASSIGN TO "g2opnfmx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-K
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SQ-R PIC X(4).
       FD IX.
       01 IX-R.
          05 IX-K PIC X.
          05 IX-D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX.
       01 FS2 PIC XX.
       01 A1  PIC X(4).
       01 A2  PIC X(4).
       PROCEDURE DIVISION.
       M-0.
           OPEN OUTPUT SQ IX
           DISPLAY "O1 " FS1 " " FS2
           WRITE SQ-R FROM "AAAA"
           MOVE "1one" TO IX-R
           WRITE IX-R
           CLOSE SQ IX
           OPEN EXTEND SHARING WITH NO OTHER SQ
           DISPLAY "O2 " FS1
           WRITE SQ-R FROM "BBBB"
           CLOSE SQ
           OPEN INPUT SHARING WITH READ ONLY SQ
                I-O SHARING WITH NO OTHER IX
           DISPLAY "O3 " FS1 " " FS2
           READ SQ INTO A1
           READ SQ INTO A2
           READ SQ
           DISPLAY "O3 SQ " A1 " " A2 " " FS1
           MOVE "1" TO IX-K
           READ IX KEY IS IX-K
           MOVE "ONE" TO IX-D
           REWRITE IX-R
           DISPLAY "O3 IX " FS2
           CLOSE SQ IX
           OPEN I-O SQ
           DISPLAY "O4 " FS1
           READ SQ
           MOVE "CCCC" TO SQ-R
           REWRITE SQ-R
           DISPLAY "O4 REWRITE " FS1
           CLOSE SQ
           OPEN INPUT SQ IX
           READ SQ INTO A1
           READ SQ INTO A2
           MOVE "1" TO IX-K
           READ IX KEY IS IX-K
           DISPLAY "O5 " A1 " " A2 " " IX-R
           CLOSE SQ IX
           GOBACK.
       END PROGRAM G2OPNFM.
      *>--- test
      *> id: pb5210_close_lock_locks_file_connector
      *> rules: [2002-GR-14.8.26.3-24]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5210 -- from COBOL-2002 a CLOSE WITH LOCK locks the
      *> FILE CONNECTOR. §2002:14.8.26.3 GR24 (§2014:14.9.26.3 GR24):
      *> "If the file connector referenced by file-name-1 is locked by a
      *> previously-executed CLOSE statement with the LOCK phrase, the
      *> execution of the OPEN statement is unsuccessful" with I-O
      *> status 38. Another file-name whose ASSIGN names the same
      *> physical file is another file connector, which no CLOSE locked:
      *> its OPEN succeeds and reads the record. (COBOL-85 locks the
      *> physical file instead: kb/Work PB5210's 1985 witness.)
      *> Each organization is exercised: sequential, relative, indexed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5210C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "pb5210cs.dat" FILE STATUS IS ST.
           SELECT S2 ASSIGN TO "pb5210cs.dat" FILE STATUS IS ST.
           SELECT R1 ASSIGN TO "pb5210cr.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK1
               FILE STATUS IS ST.
           SELECT R2 ASSIGN TO "pb5210cr.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK2
               FILE STATUS IS ST.
           SELECT I1 ASSIGN TO "pb5210ci.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS K1
               FILE STATUS IS ST.
           SELECT I2 ASSIGN TO "pb5210ci.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS K2
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  S1.
       01  S1-REC PIC X(4).
       FD  S2.
       01  S2-REC PIC X(4).
       FD  R1.
       01  R1-REC PIC X(4).
       FD  R2.
       01  R2-REC PIC X(4).
       FD  I1.
       01  I1-REC.
           05 K1 PIC X(4).
       FD  I2.
       01  I2-REC.
           05 K2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST  PIC XX.
       01  RK1 PIC 9(4).
       01  RK2 PIC 9(4).
       PROCEDURE DIVISION.
       P-SEQ.
           OPEN OUTPUT S1.
           MOVE "SSSS" TO S1-REC.
           WRITE S1-REC.
           CLOSE S1 WITH LOCK.
           DISPLAY "SEQ CLOSE S1 WITH LOCK " ST.
           OPEN INPUT S1.
           DISPLAY "SEQ OPEN INPUT S1 " ST.
           OPEN INPUT S2.
           DISPLAY "SEQ OPEN INPUT S2 " ST.
           MOVE SPACES TO S2-REC.
           READ S2 AT END CONTINUE END-READ.
           DISPLAY "SEQ READ S2 " ST " " S2-REC.
           CLOSE S2.
           OPEN EXTEND S1.
           DISPLAY "SEQ OPEN EXTEND S1 " ST.
       P-REL.
           OPEN OUTPUT R1.
           MOVE 1 TO RK1.
           MOVE "RRRR" TO R1-REC.
           WRITE R1-REC INVALID KEY CONTINUE END-WRITE.
           CLOSE R1 WITH LOCK.
           DISPLAY "REL CLOSE R1 WITH LOCK " ST.
           OPEN I-O R1.
           DISPLAY "REL OPEN I-O R1 " ST.
           OPEN INPUT R2.
           DISPLAY "REL OPEN INPUT R2 " ST.
           MOVE 1 TO RK2.
           MOVE SPACES TO R2-REC.
           READ R2 INVALID KEY CONTINUE END-READ.
           DISPLAY "REL READ R2 " ST " " R2-REC.
           CLOSE R2.
       P-IDX.
           OPEN OUTPUT I1.
           MOVE "IIII" TO K1.
           WRITE I1-REC INVALID KEY CONTINUE END-WRITE.
           CLOSE I1 WITH LOCK.
           DISPLAY "IDX CLOSE I1 WITH LOCK " ST.
           OPEN OUTPUT I1.
           DISPLAY "IDX OPEN OUTPUT I1 " ST.
           OPEN INPUT I2.
           DISPLAY "IDX OPEN INPUT I2 " ST.
           MOVE "IIII" TO K2.
           READ I2 INVALID KEY CONTINUE END-READ.
           DISPLAY "IDX READ I2 " ST " " K2.
           CLOSE I2.
           GOBACK.
       END PROGRAM PB5210C.
      *>--- test
      *> id: pb6522_cancel_new_connector_not_locked
      *> rules: [2002-GR-14.8.26.3-24, 2002-GR-14.8.5.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB6522 -- from COBOL-2002 a CLOSE WITH LOCK locks the
      *> FILE CONNECTOR: §2002:14.8.26.3 GR24 "If the file connector
      *> referenced by file-name-1 is locked by a previously-executed
      *> CLOSE statement with the LOCK phrase, the execution of the OPEN
      *> statement is unsuccessful" (status 38). A CANCELed program
      *> called again "is in its initial state" (§2002:14.8.5.3 GR3),
      *> and "The initial state of a file connector is that it is not
      *> in an open mode" (§2002:8.6.3): its connectors are NEW ones,
      *> which no CLOSE locked. So the second activation of PB6522S
      *> opens both files again with 00, where the first activation's
      *> re-OPEN after its own CLOSE WITH LOCK answered 38.
      *> Why each leg can fail: a registry that keeps the lock of a
      *> displaced connector answers 38 to the second activation's
      *> OPENs (the defect PB6522 fixed); one that never locked answers
      *> 00 to the first activation's re-OPENs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6522M.
       PROCEDURE DIVISION.
           CALL "PB6522S"
           CANCEL "PB6522S"
           CALL "PB6522S"
           GOBACK.
       END PROGRAM PB6522M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6522S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "pb6522s.dat" FILE STATUS IS ST.
           SELECT I1 ASSIGN TO "pb6522i.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS K1
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  S1.
       01  S1-REC PIC X(4).
       FD  I1.
       01  I1-REC.
           05 K1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST  PIC XX.
       PROCEDURE DIVISION.
       P-SEQ.
           OPEN OUTPUT S1
           DISPLAY "S1 OPEN " ST
           CLOSE S1 WITH LOCK
           DISPLAY "S1 CLOSE " ST
           OPEN INPUT S1
           DISPLAY "S1 REOPEN " ST.
       P-IDX.
           OPEN OUTPUT I1
           DISPLAY "I1 OPEN " ST
           CLOSE I1 WITH LOCK
           DISPLAY "I1 CLOSE " ST
           OPEN INPUT I1
           DISPLAY "I1 REOPEN " ST
           GOBACK.
       END PROGRAM PB6522S.
      *>--- test
      *> id: g2002_open_unsuccessful_order
      *> rules: [2002-GR-14.8.26.3-25]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR25 - "If the execution of the OPEN statement is
      *> unsuccessful, the physical file is not affected and the following
      *> actions take place in the following order: a) A value is placed
      *> in the I-O status ... b) The level-3 EC-I-O exception condition
      *> associated with the I-O status value is set to exist. c) Any
      *> applicable USE FOR EXCEPTION or USE AFTER EXCEPTION procedure is
      *> executed".
      *> Checking for EC-I-O is turned on, so b) raises the condition
      *> (§2002:14.5.12.1: "When checking for EC-I-O exception conditions
      *> is enabled, the associated exception conditions are raised based
      *> on the resulting I-O status value"). Step c) is a format 3
      *> USE AFTER EXCEPTION CONDITION EC-I-O FILE f (§2002:14.8.45.2
      *> SR13), selected by §2002:14.8.45.3 GR3d (level-2 name, FILE).
      *> Inside it the status already holds a)'s value and EXCEPTION-
      *> STATUS already names b)'s condition, so a) and b) both precede
      *> c). The format 3 USE names an exception-name of a higher level
      *> in the condition's hierarchy, so §2002:14.5.12.1.2 GR2
      *> applies (a format 1 USE names none, and item 4 would end the
      *> run). The declarative ends in RESUME AT NEXT STATEMENT, so it
      *> does not complete normally (§2002:14.5.12.1.1) and the run
      *> continues.
      *> EXCEPTION-STATUS is 31 characters, space-filled (§2002:15.28.2
      *> RV1); the DISPLAY appends "|".
      *>   Leg 1, F is not optional and not present:
      *>   USE FS=35 EXC=EC-I-O-PERMANENT-ERROR  §2002:9.1.12.5 GR4;
      *>                 the '3' class is EC-I-O-PERMANENT-ERROR (9.1.12).
      *>   AFTER1=35 USE=1
      *>   USE FS=35 ... and AGAIN=35 USE=2: the failed OPEN INPUT did not
      *>                 create the file ("the physical file is not
      *>                 affected").
      *>   Leg 2, G is open OUTPUT and holds AAAA:
      *>   USE GS=41 EXC=EC-I-O-LOGIC-ERROR      §2002:14.8.26.3 GR1;
      *>                 the '4' class is EC-I-O-LOGIC-ERROR.
      *>   AFTER2=41 USE=3
      *>   W2=00         G is still open OUTPUT: the second OPEN OUTPUT
      *>                 neither closed it nor emptied it (an OPEN OUTPUT
      *>                 that took effect would leave "no records", GR16).
      *>   G1=AAAA G2=BBBB G3=10: both records survive.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPN07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2opn07-absent.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "g2opn07g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       FD G.
       01 G-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 GS PIC XX.
       01 WS-USE PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-F SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O FILE F.
       IO-F-P.
           ADD 1 TO WS-USE
           DISPLAY "USE FS=" FS " EXC=" FUNCTION EXCEPTION-STATUS "|"
           RESUME AT NEXT STATEMENT.
       IO-G SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O FILE G.
       IO-G-P.
           ADD 1 TO WS-USE
           DISPLAY "USE GS=" GS " EXC=" FUNCTION EXCEPTION-STATUS "|"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       LEG-1.
           OPEN INPUT F
           DISPLAY "AFTER1=" FS " USE=" WS-USE
           OPEN INPUT F
           DISPLAY "AGAIN=" FS " USE=" WS-USE.
       LEG-2.
           OPEN OUTPUT G
           DISPLAY "OPEN-G=" GS
           MOVE "AAAA" TO G-REC
           WRITE G-REC
           OPEN OUTPUT G
           DISPLAY "AFTER2=" GS " USE=" WS-USE
           MOVE "BBBB" TO G-REC
           WRITE G-REC
           DISPLAY "W2=" GS
           CLOSE G
           OPEN INPUT G
           READ G AT END MOVE "EOF" TO G-REC END-READ
           DISPLAY "G1=" G-REC
           READ G AT END MOVE "EOF" TO G-REC END-READ
           DISPLAY "G2=" G-REC
           READ G AT END MOVE "EOF" TO G-REC END-READ
           DISPLAY "G3=" GS
           CLOSE G
           GOBACK.
       END PROGRAM G2OPN07.
      *>--- test
      *> id: g2002_open_not_open_connector
      *> rules: [2002-GR-14.8.26.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR4 - "When a file connector is not open, no
      *> statement shall be executed that references the associated
      *> file-name, either explicitly or implicitly, except for a MERGE or
      *> SORT statement with the USING or GIVING phrase, or an OPEN
      *> statement." Both halves are exercised on connectors that are not
      *> open: the forbidden statements each answer their own 2002 logic
      *> error status and leave the file alone, and the two exempt verbs
      *> (SORT USING/GIVING and OPEN) work.
      *> The run is deterministic because the forbidden statements are
      *> caught by a format 1 USE declarative that ends in RESUME AT NEXT
      *> STATEMENT (§2002:14.8.31.3 GR2), so no implementor choice about
      *> continuing after a fatal I-O status (§2002:9.1.12) is reached;
      *> USE counts its runs.
      *>   OPEN=00, W1, W2=00, CLOSE=00: F is created with BBBB, AAAA.
      *>   F is now not open:
      *>   CLOSE-NOT-OPEN=42  §2002:9.1.12.6 GR2, "A CLOSE or UNLOCK
      *>              statement is attempted for a file connector that is not in an
      *>              open mode"; USE=1.
      *>   UNLOCK=42  the same item; USE=2.
      *>   READ=47    item 7, "a READ or START statement is attempted
      *>              referencing a file connector that is not open in the
      *>              input or I-O mode"; the AT END imperative does not
      *>              run ('47' is no at end condition); USE=3.
      *>   START=47   the same item 7; USE=4.
      *>   WRITE=48   item 8 a), sequential access, "not open in the extend
      *>              or output mode"; USE=5.
      *>   REWRITE=4  item 9 ('49') and item 3 ('43': the last statement
      *>              was not a successful READ) both apply, and "If more
      *>              than one value applies, the implementor determines
      *>              which" (§2002:9.1.12), so only the logic-error class
      *>              digit '4' is pinned; USE=6.
      *>   DELETE=49  R is RANDOM access, so item 3 (sequential access
      *>              only) cannot apply: item 9 alone; USE=7.
      *>   The exempt SORT: F (USING) and G (GIVING) are both not open,
      *>   which §2002:14.8.36.3 GR8 a) and c) require; G receives F's
      *>   records in ascending key order: G1=AAAA, G2=BBBB, G3=10.
      *>   The exempt OPEN: OPEN INPUT F succeeds (REOPEN=00), and F still
      *>   holds exactly BBBB, AAAA, then '10' (§2002:9.1.12.3 GR1a):
      *>   the forbidden WRITE added nothing (§2002:14.8.47.3 GR13, "the
      *>   write operation does not take place"). USE stays 7: the AT END
      *>   phrase takes precedence (§2002:9.1.12).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPN04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2opn04f.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
           SELECT R ASSIGN TO "g2opn04r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS RS.
           SELECT G ASSIGN TO "g2opn04g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS GS.
           SELECT W ASSIGN TO "g2opn04w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       FD R.
       01 R-REC PIC X(4).
       FD G.
       01 G-REC PIC X(4).
       SD W.
       01 W-REC.
          05 W-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 RS PIC XX.
       01 GS PIC XX.
       01 RK PIC 9(4) VALUE 1.
       01 WS-USE PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F R.
       IO-ERR-P.
           ADD 1 TO WS-USE
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F
           DISPLAY "OPEN=" ST
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "W1=" ST
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "W2=" ST
           CLOSE F
           DISPLAY "CLOSE=" ST
           CLOSE F
           DISPLAY "CLOSE-NOT-OPEN=" ST " USE=" WS-USE
           UNLOCK F
           DISPLAY "UNLOCK=" ST " USE=" WS-USE
           READ F AT END DISPLAY "READ AT END RAN" END-READ
           DISPLAY "READ=" ST " USE=" WS-USE
           START F FIRST
           DISPLAY "START=" ST " USE=" WS-USE
           WRITE F-REC
           DISPLAY "WRITE=" ST " USE=" WS-USE
           REWRITE F-REC
           DISPLAY "REWRITE=" ST(1:1) " USE=" WS-USE
           DELETE R RECORD INVALID KEY DISPLAY "DELETE INVALID KEY"
           END-DELETE
           DISPLAY "DELETE=" RS " USE=" WS-USE
           SORT W ON ASCENDING KEY W-KEY USING F GIVING G
           OPEN INPUT G
           READ G AT END MOVE "EOF" TO G-REC END-READ
           DISPLAY "G1=" GS " " G-REC
           READ G AT END MOVE "EOF" TO G-REC END-READ
           DISPLAY "G2=" GS " " G-REC
           READ G AT END MOVE "EOF" TO G-REC END-READ
           DISPLAY "G3=" GS
           CLOSE G
           OPEN INPUT F
           DISPLAY "REOPEN=" ST " USE=" WS-USE
           READ F AT END MOVE "EOF" TO F-REC END-READ
           DISPLAY "F1=" ST " " F-REC
           READ F AT END MOVE "EOF" TO F-REC END-READ
           DISPLAY "F2=" ST " " F-REC
           READ F AT END MOVE "EOF" TO F-REC END-READ
           DISPLAY "F3=" ST " USE=" WS-USE
           CLOSE F
           GOBACK.
       END PROGRAM G2OPN04.
      *>--- test
      *> id: g2002_open_report_before_initiate
      *> rules: [2002-GR-14.8.26.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR5 - "The OPEN statement for a report file
      *> connector shall be executed before the execution of an INITIATE
      *> statement that references a report-name that is associated with
      *> file-name-1." The detection half is §2002:14.8.20.3 GR3: "If the
      *> file connector is not open in the output or extend mode, the
      *> EC-REPORT-FILE-MODE exception condition is set to exist and no
      *> action is taken on the report."
      *> Checking for both report exceptions is turned on; each fatal
      *> exception runs its declarative, which ends in RESUME AT NEXT
      *> STATEMENT, so the declarative does not complete normally
      *> (§2002:14.5.12.1.1) and the run continues (§2002:14.8.31.3 GR2).
      *>   ARM 1, RPT never opened:
      *>   HANDLED-F=EC-REPORT-FILE-MODE   the INITIATE (GR3).
      *>   PC1=07   PAGE-COUNTER was set to 7 before it; "no action is
      *>            taken on the report", so the INITIATE's "PAGE-COUNTER
      *>            is set to 1" (§2002:14.8.20.3 GR1c did not happen.
      *>   HANDLED-I=EC-REPORT-INACTIVE    the GENERATE: the report never
      *>            entered the active state (§2002:14.8.20.3 GR4), and
      *>            §2002:14.8.15.3 GR7 requires it.
      *>   HANDLED-I=EC-REPORT-INACTIVE    the TERMINATE (§2002:14.8.42.3
      *>            GR1).
      *>   ARM 2, after OPEN OUTPUT and ARM 3, after OPEN EXTEND: the
      *>   INITIATE succeeds, so no declarative runs, PAGE-COUNTER is 1
      *>   (PC2=01, PC3=01, each from a preset 7), and GENERATE and
      *>   TERMINATE raise nothing.
      *> EXCEPTION-STATUS is "A 31-character, left-justified, alphanumeric
      *> character string" with "all unused characters" spaces
      *> (§2002:15.28.2 RV1), so each name is followed by spaces up to 31
      *> characters and then the "|" the DISPLAY appends.
      *> PAGE-COUNTER may be referenced in the procedure division wherever
      *> an integer data item may appear (§2002:8.4.2.14.2 SR1).
       >>TURN EC-REPORT-FILE-MODE EC-REPORT-INACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPN05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "g2opn05.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-FM.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 4.
       01 WS-PC PIC 99.
       REPORT SECTION.
       RD R-FM PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-FM TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "D=".
          02 COLUMN 3 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HF SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-FILE-MODE.
       HF-P.
           DISPLAY "HANDLED-F="
               FUNCTION EXCEPTION-STATUS "|"
           RESUME AT NEXT STATEMENT.
       HI SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-INACTIVE.
       HI-P.
           DISPLAY "HANDLED-I="
               FUNCTION EXCEPTION-STATUS "|"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       ARM-1.
           MOVE 7 TO PAGE-COUNTER
           INITIATE R-FM
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC1=" WS-PC
           GENERATE DET-FM
           TERMINATE R-FM.
       ARM-2.
           OPEN OUTPUT RPT
           MOVE 7 TO PAGE-COUNTER
           INITIATE R-FM
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC2=" WS-PC
           GENERATE DET-FM
           TERMINATE R-FM
           CLOSE RPT.
       ARM-3.
           OPEN EXTEND RPT
           MOVE 5 TO WS-N
           MOVE 7 TO PAGE-COUNTER
           INITIATE R-FM
           MOVE PAGE-COUNTER TO WS-PC
           DISPLAY "PC3=" WS-PC
           GENERATE DET-FM
           TERMINATE R-FM
           CLOSE RPT
           DISPLAY "DONE"
           GOBACK.
       END PROGRAM G2OPN05.
      *>--- test
      *> id: g2002_open_table21_indexed
      *> rules: [2002-GR-14.8.26.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR6 - "For a given file connector, an OPEN
      *> statement shall be successfully executed prior to the execution
      *> of any other permissible input-output statement. In table 21,
      *> ... 'X' at an intersection indicates that the specified
      *> statement, used in the access mode given for that row, may be
      *> used with the open mode given at the top of the column."
      *> Every cell of Table 21 for the organizations below is executed
      *> after a successful OPEN in that mode: an X cell succeeds ('00',
      *> §2002:9.1.12.1 GR1) and a blank cell is refused with the
      *> logic-error status §2002:9.1.12.6 gives it:
      *>   READ or START not open input or I-O ............ item 7, '47'
      *>   WRITE, sequential access, not extend or output .. item 8a, '48'
      *>   WRITE, random or dynamic, not I-O or output ..... item 8b, '48'
      *>   DELETE or REWRITE not open I-O .................. item 9, '49'
      *> (the WRITE value is also §2002:14.8.47.3 GR1 outright).
      *> In SEQUENTIAL access, item 3 ('43': the last I-O statement before
      *> a DELETE or REWRITE was not a successful READ) can apply beside
      *> item 9, and "If more than one value applies, the implementor
      *> determines which" (§2002:9.1.12). The input-mode REWRITE and
      *> DELETE are therefore each placed right after a successful READ,
      *> so item 9 alone applies ('49'); in output and extend mode no READ
      *> can succeed, so those cells display only the class digit '4'.
      *> Random and dynamic access are outside item 3 and pin '49'.
      *> A format 1 USE declarative ending in RESUME AT NEXT STATEMENT
      *> (§2002:14.8.31.3 GR2) takes every refused statement, so continuing
      *> past a fatal status is not left to the implementor (§2002:9.1.12).
      *> The Random/START cell is a compile-time matter (§2002:14.8.37.2
      *> SR1) and is not written.
      *> Organization: INDEXED in sequential, random and dynamic access
      *> (EXTEND only in sequential access, §2002:14.8.26.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPN6B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XS ASSIGN TO "g2opn6b-xs.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST-S.
           SELECT XR ASSIGN TO "g2opn6b-xr.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XR-KEY
               FILE STATUS IS ST-R.
           SELECT XV ASSIGN TO "g2opn6b-xv.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XV-KEY
               FILE STATUS IS ST-V.
       DATA DIVISION.
       FILE SECTION.
       FD XS.
       01 XS-REC.
          05 XS-KEY PIC X(4).
          05 XS-VAL PIC X(3).
       FD XR.
       01 XR-REC.
          05 XR-KEY PIC X(4).
          05 XR-VAL PIC X(3).
       FD XV.
       01 XV-REC.
          05 XV-KEY PIC X(4).
          05 XV-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST-S PIC XX.
       01 ST-R PIC XX.
       01 ST-V PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON XS XR XV.
       IO-ERR-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT XS
           DISPLAY "XS-O-OPEN=" ST-S
           MOVE "K001" TO XS-KEY
           MOVE "V01" TO XS-VAL
           WRITE XS-REC
           DISPLAY "XS-O-W=" ST-S
           MOVE "K002" TO XS-KEY
           MOVE "V02" TO XS-VAL
           WRITE XS-REC
           DISPLAY "XS-O-W2=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-O-R=" ST-S
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XS-O-ST=" ST-S
           REWRITE XS-REC
           DISPLAY "XS-O-RW=" ST-S(1:1)
           DELETE XS RECORD
           DISPLAY "XS-O-D=" ST-S(1:1)
           CLOSE XS
           OPEN INPUT XS
           DISPLAY "XS-I-OPEN=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-I-R=" ST-S
           REWRITE XS-REC
           DISPLAY "XS-I-RW=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-I-R2=" ST-S
           DELETE XS RECORD
           DISPLAY "XS-I-D=" ST-S
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XS-I-ST=" ST-S
           WRITE XS-REC
           DISPLAY "XS-I-W=" ST-S
           CLOSE XS
           OPEN I-O XS
           DISPLAY "XS-IO-OPEN=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-IO-R=" ST-S
           REWRITE XS-REC
           DISPLAY "XS-IO-RW=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-IO-R2=" ST-S
           DELETE XS RECORD
           DISPLAY "XS-IO-D=" ST-S
           MOVE "K001" TO XS-KEY
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XS-IO-ST=" ST-S
           WRITE XS-REC
           DISPLAY "XS-IO-W=" ST-S
           CLOSE XS
           OPEN EXTEND XS
           DISPLAY "XS-E-OPEN=" ST-S
           MOVE "K003" TO XS-KEY
           MOVE "V03" TO XS-VAL
           WRITE XS-REC
           DISPLAY "XS-E-W=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-E-R=" ST-S
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XS-E-ST=" ST-S
           REWRITE XS-REC
           DISPLAY "XS-E-RW=" ST-S(1:1)
           DELETE XS RECORD
           DISPLAY "XS-E-D=" ST-S(1:1)
           CLOSE XS
           OPEN OUTPUT XR
           DISPLAY "XR-O-OPEN=" ST-R
           MOVE "K001" TO XR-KEY
           MOVE "V01" TO XR-VAL
           WRITE XR-REC
           DISPLAY "XR-O-W=" ST-R
           MOVE "K002" TO XR-KEY
           MOVE "V02" TO XR-VAL
           WRITE XR-REC
           DISPLAY "XR-O-W2=" ST-R
           READ XR
           DISPLAY "XR-O-R=" ST-R
           REWRITE XR-REC
           DISPLAY "XR-O-RW=" ST-R
           DELETE XR RECORD
           DISPLAY "XR-O-D=" ST-R
           CLOSE XR
           OPEN INPUT XR
           DISPLAY "XR-I-OPEN=" ST-R
           MOVE "K001" TO XR-KEY
           READ XR
           DISPLAY "XR-I-R=" ST-R
           WRITE XR-REC
           DISPLAY "XR-I-W=" ST-R
           REWRITE XR-REC
           DISPLAY "XR-I-RW=" ST-R
           DELETE XR RECORD
           DISPLAY "XR-I-D=" ST-R
           CLOSE XR
           OPEN I-O XR
           DISPLAY "XR-IO-OPEN=" ST-R
           MOVE "K001" TO XR-KEY
           READ XR
           DISPLAY "XR-IO-R=" ST-R
           REWRITE XR-REC
           DISPLAY "XR-IO-RW=" ST-R
           MOVE "K003" TO XR-KEY
           MOVE "V03" TO XR-VAL
           WRITE XR-REC
           DISPLAY "XR-IO-W=" ST-R
           MOVE "K002" TO XR-KEY
           DELETE XR RECORD
           DISPLAY "XR-IO-D=" ST-R
           CLOSE XR
           OPEN OUTPUT XV
           DISPLAY "XV-O-OPEN=" ST-V
           MOVE "K001" TO XV-KEY
           MOVE "V01" TO XV-VAL
           WRITE XV-REC
           DISPLAY "XV-O-W=" ST-V
           MOVE "K002" TO XV-KEY
           MOVE "V02" TO XV-VAL
           WRITE XV-REC
           DISPLAY "XV-O-W2=" ST-V
           READ XV
           DISPLAY "XV-O-R=" ST-V
           START XV KEY IS EQUAL TO XV-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XV-O-ST=" ST-V
           REWRITE XV-REC
           DISPLAY "XV-O-RW=" ST-V
           DELETE XV RECORD
           DISPLAY "XV-O-D=" ST-V
           CLOSE XV
           OPEN INPUT XV
           DISPLAY "XV-I-OPEN=" ST-V
           MOVE "K001" TO XV-KEY
           READ XV
           DISPLAY "XV-I-R=" ST-V
           START XV KEY IS EQUAL TO XV-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XV-I-ST=" ST-V
           WRITE XV-REC
           DISPLAY "XV-I-W=" ST-V
           REWRITE XV-REC
           DISPLAY "XV-I-RW=" ST-V
           DELETE XV RECORD
           DISPLAY "XV-I-D=" ST-V
           CLOSE XV
           OPEN I-O XV
           DISPLAY "XV-IO-OPEN=" ST-V
           MOVE "K001" TO XV-KEY
           READ XV
           DISPLAY "XV-IO-R=" ST-V
           REWRITE XV-REC
           DISPLAY "XV-IO-RW=" ST-V
           MOVE "K003" TO XV-KEY
           MOVE "V03" TO XV-VAL
           WRITE XV-REC
           DISPLAY "XV-IO-W=" ST-V
           MOVE "K001" TO XV-KEY
           START XV KEY IS EQUAL TO XV-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XV-IO-ST=" ST-V
           MOVE "K002" TO XV-KEY
           DELETE XV RECORD
           DISPLAY "XV-IO-D=" ST-V
           CLOSE XV
           GOBACK.
       END PROGRAM G2OPN6B.
      *>--- test
      *> id: g2002_open_table21_seq_relative
      *> rules: [2002-GR-14.8.26.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR6 - "For a given file connector, an OPEN
      *> statement shall be successfully executed prior to the execution
      *> of any other permissible input-output statement. In table 21,
      *> ... 'X' at an intersection indicates that the specified
      *> statement, used in the access mode given for that row, may be
      *> used with the open mode given at the top of the column."
      *> Every cell of Table 21 for the organizations below is executed
      *> after a successful OPEN in that mode: an X cell succeeds ('00',
      *> §2002:9.1.12.1 GR1) and a blank cell is refused with the
      *> logic-error status §2002:9.1.12.6 gives it:
      *>   READ or START not open input or I-O ............ item 7, '47'
      *>   WRITE, sequential access, not extend or output .. item 8a, '48'
      *>   WRITE, random or dynamic, not I-O or output ..... item 8b, '48'
      *>   DELETE or REWRITE not open I-O .................. item 9, '49'
      *> (the WRITE value is also §2002:14.8.47.3 GR1 outright).
      *> In SEQUENTIAL access, item 3 ('43': the last I-O statement before
      *> a DELETE or REWRITE was not a successful READ) can apply beside
      *> item 9, and "If more than one value applies, the implementor
      *> determines which" (§2002:9.1.12). The input-mode REWRITE and
      *> DELETE are therefore each placed right after a successful READ,
      *> so item 9 alone applies ('49'); in output and extend mode no READ
      *> can succeed, so those cells display only the class digit '4'.
      *> Random and dynamic access are outside item 3 and pin '49'.
      *> A format 1 USE declarative ending in RESUME AT NEXT STATEMENT
      *> (§2002:14.8.31.3 GR2) takes every refused statement, so continuing
      *> past a fatal status is not left to the implementor (§2002:9.1.12).
      *> The Random/START cell is a compile-time matter (§2002:14.8.37.2
      *> SR1) and is not written.
      *> Organizations: SEQUENTIAL (sequential access; START with FIRST
      *> or LAST, §2002:14.8.37.2 SR2) and RELATIVE in sequential, random
      *> and dynamic access.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPN6A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT QS ASSIGN TO "g2opn6a-q.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT RS ASSIGN TO "g2opn6a-rs.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RKS
               FILE STATUS IS ST-S.
           SELECT RR ASSIGN TO "g2opn6a-rr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKR
               FILE STATUS IS ST-R.
           SELECT RV ASSIGN TO "g2opn6a-rd.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RKD
               FILE STATUS IS ST-D.
       DATA DIVISION.
       FILE SECTION.
       FD QS.
       01 Q-REC PIC X(6).
       FD RS.
       01 S-REC PIC X(6).
       FD RR.
       01 R-REC PIC X(6).
       FD RV.
       01 D-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 RKS  PIC 9(4).
       01 RKR  PIC 9(4).
       01 RKD  PIC 9(4).
       01 ST-Q PIC XX.
       01 ST-S PIC XX.
       01 ST-R PIC XX.
       01 ST-D PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON QS RS RR RV.
       IO-ERR-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT QS
           DISPLAY "QS-O-OPEN=" ST-Q
           MOVE "Q00001" TO Q-REC
           WRITE Q-REC
           DISPLAY "QS-O-W=" ST-Q
           MOVE "Q00002" TO Q-REC
           WRITE Q-REC
           DISPLAY "QS-O-W2=" ST-Q
           READ QS AT END CONTINUE END-READ
           DISPLAY "QS-O-R=" ST-Q
           REWRITE Q-REC
           DISPLAY "QS-O-RW=" ST-Q(1:1)
           START QS FIRST
               INVALID KEY CONTINUE
               NOT INVALID KEY CONTINUE
           END-START
           DISPLAY "QS-O-ST=" ST-Q
           CLOSE QS
           OPEN INPUT QS
           DISPLAY "QS-I-OPEN=" ST-Q
           READ QS AT END CONTINUE END-READ
           DISPLAY "QS-I-R=" ST-Q
           REWRITE Q-REC
           DISPLAY "QS-I-RW=" ST-Q
           WRITE Q-REC
           DISPLAY "QS-I-W=" ST-Q
           START QS FIRST
               INVALID KEY CONTINUE
               NOT INVALID KEY CONTINUE
           END-START
           DISPLAY "QS-I-ST=" ST-Q
           CLOSE QS
           OPEN I-O QS
           DISPLAY "QS-IO-OPEN=" ST-Q
           READ QS AT END CONTINUE END-READ
           DISPLAY "QS-IO-R=" ST-Q
           REWRITE Q-REC
           DISPLAY "QS-IO-RW=" ST-Q
           WRITE Q-REC
           DISPLAY "QS-IO-W=" ST-Q
           START QS LAST
               INVALID KEY CONTINUE
               NOT INVALID KEY CONTINUE
           END-START
           DISPLAY "QS-IO-ST=" ST-Q
           CLOSE QS
           OPEN EXTEND QS
           DISPLAY "QS-E-OPEN=" ST-Q
           MOVE "Q00003" TO Q-REC
           WRITE Q-REC
           DISPLAY "QS-E-W=" ST-Q
           READ QS AT END CONTINUE END-READ
           DISPLAY "QS-E-R=" ST-Q
           REWRITE Q-REC
           DISPLAY "QS-E-RW=" ST-Q(1:1)
           START QS LAST
               INVALID KEY CONTINUE
               NOT INVALID KEY CONTINUE
           END-START
           DISPLAY "QS-E-ST=" ST-Q
           CLOSE QS
           OPEN OUTPUT RS
           DISPLAY "RS-O-OPEN=" ST-S
           MOVE "R00001" TO S-REC
           WRITE S-REC
           DISPLAY "RS-O-W=" ST-S
           MOVE "R00002" TO S-REC
           WRITE S-REC
           DISPLAY "RS-O-W2=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-O-R=" ST-S
           MOVE 1 TO RKS
           START RS KEY IS EQUAL TO RKS
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RS-O-ST=" ST-S
           REWRITE S-REC
           DISPLAY "RS-O-RW=" ST-S(1:1)
           DELETE RS RECORD
           DISPLAY "RS-O-D=" ST-S(1:1)
           CLOSE RS
           OPEN INPUT RS
           DISPLAY "RS-I-OPEN=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-I-R=" ST-S
           REWRITE S-REC
           DISPLAY "RS-I-RW=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-I-R2=" ST-S
           DELETE RS RECORD
           DISPLAY "RS-I-D=" ST-S
           MOVE 1 TO RKS
           START RS KEY IS EQUAL TO RKS
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RS-I-ST=" ST-S
           WRITE S-REC
           DISPLAY "RS-I-W=" ST-S
           CLOSE RS
           OPEN I-O RS
           DISPLAY "RS-IO-OPEN=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-IO-R=" ST-S
           REWRITE S-REC
           DISPLAY "RS-IO-RW=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-IO-R2=" ST-S
           DELETE RS RECORD
           DISPLAY "RS-IO-D=" ST-S
           MOVE 1 TO RKS
           START RS KEY IS EQUAL TO RKS
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RS-IO-ST=" ST-S
           WRITE S-REC
           DISPLAY "RS-IO-W=" ST-S
           CLOSE RS
           OPEN EXTEND RS
           DISPLAY "RS-E-OPEN=" ST-S
           MOVE "R00003" TO S-REC
           WRITE S-REC
           DISPLAY "RS-E-W=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-E-R=" ST-S
           MOVE 1 TO RKS
           START RS KEY IS EQUAL TO RKS
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RS-E-ST=" ST-S
           REWRITE S-REC
           DISPLAY "RS-E-RW=" ST-S(1:1)
           DELETE RS RECORD
           DISPLAY "RS-E-D=" ST-S(1:1)
           CLOSE RS
           OPEN OUTPUT RR
           DISPLAY "RR-O-OPEN=" ST-R
           MOVE 1 TO RKR
           MOVE "R00001" TO R-REC
           WRITE R-REC
           DISPLAY "RR-O-W=" ST-R
           MOVE 2 TO RKR
           MOVE "R00002" TO R-REC
           WRITE R-REC
           DISPLAY "RR-O-W2=" ST-R
           MOVE 1 TO RKR
           READ RR
           DISPLAY "RR-O-R=" ST-R
           REWRITE R-REC
           DISPLAY "RR-O-RW=" ST-R
           DELETE RR RECORD
           DISPLAY "RR-O-D=" ST-R
           CLOSE RR
           OPEN INPUT RR
           DISPLAY "RR-I-OPEN=" ST-R
           MOVE 1 TO RKR
           READ RR
           DISPLAY "RR-I-R=" ST-R
           WRITE R-REC
           DISPLAY "RR-I-W=" ST-R
           REWRITE R-REC
           DISPLAY "RR-I-RW=" ST-R
           DELETE RR RECORD
           DISPLAY "RR-I-D=" ST-R
           CLOSE RR
           OPEN I-O RR
           DISPLAY "RR-IO-OPEN=" ST-R
           MOVE 1 TO RKR
           READ RR
           DISPLAY "RR-IO-R=" ST-R
           REWRITE R-REC
           DISPLAY "RR-IO-RW=" ST-R
           MOVE 3 TO RKR
           MOVE "R00003" TO R-REC
           WRITE R-REC
           DISPLAY "RR-IO-W=" ST-R
           MOVE 2 TO RKR
           DELETE RR RECORD
           DISPLAY "RR-IO-D=" ST-R
           CLOSE RR
           OPEN OUTPUT RV
           DISPLAY "RV-O-OPEN=" ST-D
           MOVE 1 TO RKD
           MOVE "R00001" TO D-REC
           WRITE D-REC
           DISPLAY "RV-O-W=" ST-D
           MOVE 2 TO RKD
           MOVE "R00002" TO D-REC
           WRITE D-REC
           DISPLAY "RV-O-W2=" ST-D
           MOVE 1 TO RKD
           READ RV
           DISPLAY "RV-O-R=" ST-D
           START RV KEY IS EQUAL TO RKD
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RV-O-ST=" ST-D
           REWRITE D-REC
           DISPLAY "RV-O-RW=" ST-D
           DELETE RV RECORD
           DISPLAY "RV-O-D=" ST-D
           CLOSE RV
           OPEN INPUT RV
           DISPLAY "RV-I-OPEN=" ST-D
           MOVE 1 TO RKD
           READ RV
           DISPLAY "RV-I-R=" ST-D
           START RV KEY IS EQUAL TO RKD
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RV-I-ST=" ST-D
           WRITE D-REC
           DISPLAY "RV-I-W=" ST-D
           REWRITE D-REC
           DISPLAY "RV-I-RW=" ST-D
           DELETE RV RECORD
           DISPLAY "RV-I-D=" ST-D
           CLOSE RV
           OPEN I-O RV
           DISPLAY "RV-IO-OPEN=" ST-D
           MOVE 1 TO RKD
           READ RV
           DISPLAY "RV-IO-R=" ST-D
           REWRITE D-REC
           DISPLAY "RV-IO-RW=" ST-D
           MOVE 3 TO RKD
           MOVE "R00003" TO D-REC
           WRITE D-REC
           DISPLAY "RV-IO-W=" ST-D
           MOVE 1 TO RKD
           START RV KEY IS EQUAL TO RKD
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RV-IO-ST=" ST-D
           MOVE 2 TO RKD
           DELETE RV RECORD
           DISPLAY "RV-IO-D=" ST-D
           CLOSE RV
           GOBACK.
       END PROGRAM G2OPN6A.
      *>--- test
      *> id: g2002_open_norewind_indexed_refused
      *> rules: [2002-SR-14.8.26.2-4]
      *> portable: unverified
      *>---
      *> §2002:14.8.26.2 SR4 - "The NO REWIND phrase may be specified
      *> only for sequential files." X is INDEXED, so OPEN OUTPUT X
      *> WITH NO REWIND violates the restriction (OUTPUT satisfies SR5,
      *> so only SR4 is broken). The refusal sits beside the accepted
      *> g2002_open_norewind_input_output, which writes the granted form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPN1X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "g2opn1x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD X.
       01 X-REC.
          05 X-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT X WITH NO REWIND
           STOP RUN.
      *>--- test
      *> id: pb6488-s2-norewind-org-2002
      *> rules: [2002-SR-14.8.26.2-4]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of g2002_open_norewind_indexed_refused, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:14.8.26.2 SR4 - "The NO REWIND phrase may be specified
      *> only for sequential files." X is INDEXED, so OPEN OUTPUT X
      *> WITH NO REWIND violates the restriction (OUTPUT satisfies SR5,
      *> so only SR4 is broken). The refusal sits beside the accepted
      *> g2002_open_norewind_input_output, which writes the granted form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2NOREWINDORG2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "g2opn1x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD X.
       01 X-REC.
          05 X-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT X WITH NO REWIND
           STOP RUN.
      *>--- test
      *> id: g2002_open_norewind_input_output
      *> rules: [2002-SR-14.8.26.2-4, 2002-SR-14.8.26.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.26.2 SR4 - "The NO REWIND phrase may be specified
      *> only for sequential files." and §2002:14.8.26.2 SR5 - "The NO
      *> REWIND phrase may be specified only when the INPUT or OUTPUT
      *> phrase is specified." Both GRANT a form: NO REWIND on a
      *> sequential file opened OUTPUT and opened INPUT. This program
      *> writes both granted forms; that it compiles and runs at all is
      *> the first assertion (a compiler that refused NO REWIND outright
      *> fails here).
      *> The statuses are derived from §2002:14.8.26.3 GR9 ("If the NO
      *> REWIND phrase is ignored, the OPEN statement is successful and
      *> the I-O status associated with file-name-1 is set to '07'") and
      *> §2002:9.1.12.1 GR5 ('07' when "an OPEN statement with the NO
      *> REWIND phrase references a physical file on a non-reel/unit
      *> medium"): the file is a disk file, so OUT-NR and IN-NR are 07.
      *> The read-back shows the opens took effect: §2002:14.8.26.3 GR16
      *> (OUTPUT creates the file), GR12 (INPUT sets the file position
      *> indicator to 1), so the two records read back in order, and the
      *> third READ is '10' (§2002:9.1.12.3 GR1a). A compiler that
      *> accepted the phrase but dropped the OPEN, or opened in another
      *> mode, fails the W/R lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPN01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2opn01.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT S WITH NO REWIND
           DISPLAY "OUT-NR=" ST
           MOVE "AAAA" TO S-REC
           WRITE S-REC
           DISPLAY "W1=" ST
           MOVE "BBBB" TO S-REC
           WRITE S-REC
           DISPLAY "W2=" ST
           CLOSE S
           DISPLAY "CLOSE1=" ST
           OPEN INPUT S WITH NO REWIND
           DISPLAY "IN-NR=" ST
           READ S AT END DISPLAY "R1 AT END" END-READ
           DISPLAY "R1=" ST " " S-REC
           READ S AT END DISPLAY "R2 AT END" END-READ
           DISPLAY "R2=" ST " " S-REC
           READ S AT END DISPLAY "R3 AT END" END-READ
           DISPLAY "R3=" ST
           CLOSE S
           DISPLAY "CLOSE2=" ST
           GOBACK.
       END PROGRAM G2OPN01.
      *>--- test
      *> id: g2002_open_norewind_io_refused
      *> rules: [2002-SR-14.8.26.2-5]
      *> portable: unverified
      *>---
      *> §2002:14.8.26.2 SR5 - "The NO REWIND phrase may be specified
      *> only when the INPUT or OUTPUT phrase is specified." S is a
      *> sequential file (SR4 holds), opened I-O WITH NO REWIND, so only
      *> SR5 is broken. The refusal sits beside the accepted
      *> g2002_open_norewind_input_output, which writes the granted form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPN1Y.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2opn1y.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O S WITH NO REWIND
           STOP RUN.
