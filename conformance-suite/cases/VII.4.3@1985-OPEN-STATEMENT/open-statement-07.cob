      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf24_06-use-85
      *> rules: [1985-GR-VII.4.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR3: "except for a MERGE statement with the
      *> USING or GIVING phrase, an OPEN statement, or a SORT
      *> statement with the USING or GIVING phrase"
      *> SORT and MERGE with USING and GIVING reference files that
      *> are not open and open and close them themselves; an ordinary
      *> WRITE to a closed file ends 48 in the USE procedure.
      *> Sibling of the withdrawn g85_bf24_06 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2406U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85bf2406f.dat"
               FILE STATUS IS ST-F.
           SELECT G ASSIGN TO "g85bf2406g.dat"
               FILE STATUS IS ST-G.
           SELECT H ASSIGN TO "g85bf2406h.dat"
               FILE STATUS IS ST-H.
           SELECT SW ASSIGN TO "g85bf2406w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  G.
       01  G-REC PIC X(4).
       FD  H.
       01  H-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-F PIC XX.
       01  ST-G PIC XX.
       01  ST-H PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-PARA.
           DISPLAY "USE-F=" ST-F.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           DISPLAY "OPEN-F=" ST-F.
           MOVE "C003" TO F-REC.
           WRITE F-REC.
           MOVE "A001" TO F-REC.
           WRITE F-REC.
           MOVE "B002" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN OUTPUT H.
           MOVE "A000" TO H-REC.
           WRITE H-REC.
           MOVE "B005" TO H-REC.
           WRITE H-REC.
           CLOSE H.
           SORT SW ON ASCENDING KEY SW-KEY USING F GIVING G.
           OPEN INPUT F.
           DISPLAY "OPEN-F2=" ST-F.
           CLOSE F.
           OPEN INPUT G.
           DISPLAY "OPEN-G=" ST-G.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G1=" G-REC.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G2=" G-REC.
           READ G AT END DISPLAY "G-EOF-EARLY".
           DISPLAY "G3=" G-REC.
           CLOSE G.
           MERGE SW ON ASCENDING KEY SW-KEY USING G H GIVING F.
           OPEN INPUT F.
           DISPLAY "OPEN-F3=" ST-F.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F1=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F2=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F3=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F4=" F-REC.
           READ F AT END DISPLAY "F-EOF-EARLY".
           DISPLAY "F5=" F-REC.
           READ F AT END DISPLAY "F-EOF".
           CLOSE F.
           WRITE F-REC.
           EXIT PROGRAM.
       END PROGRAM G85BF2406U.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-4
      *> rules: [1985-GR-VII.4.3.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.4.3.4 GR4 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c1.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       01  USE-COUNT PIC 99 VALUE ZERO.
       01  USE-COUNT-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           ADD 1 TO USE-COUNT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-NOT-OPEN.
           READ SQ-FILE.
           DISPLAY "NOT OPEN READ    " SQ-STATUS.
           MOVE "REC-0000" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "NOT OPEN WRITE   " SQ-STATUS.
       P-OUTPUT.
           OPEN OUTPUT SQ-FILE.
           DISPLAY "OPEN OUTPUT      " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "OUTPUT READ      " SQ-STATUS.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "OUTPUT WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-INPUT.
           OPEN INPUT SQ-FILE.
           DISPLAY "OPEN INPUT       " SQ-STATUS.
           MOVE "REC-0002" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "INPUT WRITE      " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "INPUT READ       " SQ-STATUS.
           REWRITE SQ-REC.
           DISPLAY "INPUT REWRITE    " SQ-STATUS.
           CLOSE SQ-FILE.
       P-I-O.
           OPEN I-O SQ-FILE.
           DISPLAY "OPEN I-O         " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "I-O READ         " SQ-STATUS.
           MOVE "REC-0003" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "I-O REWRITE      " SQ-STATUS.
           MOVE "REC-0004" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "I-O WRITE        " SQ-STATUS.
           CLOSE SQ-FILE.
       P-EXTEND.
           OPEN EXTEND SQ-FILE.
           DISPLAY "OPEN EXTEND      " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "EXTEND READ      " SQ-STATUS.
           MOVE "REC-0005" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "EXTEND WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-CHECK.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           DISPLAY "RECORD 1 " SQ-REC " " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "RECORD 2 " SQ-REC " " SQ-STATUS.
           READ SQ-FILE AT END DISPLAY "AT END           " SQ-STATUS.
           CLOSE SQ-FILE.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE PROCEDURE RAN " USE-COUNT-E " TIMES".
           EXIT PROGRAM.
       END PROGRAM W85C1.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-4-use-47-85
      *> rules: [1985-GR-VII.4.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR4: "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements"
      *> §1985:VII.1.3.5: "The execution of a READ statement is
      *> attempted on a file not open in the input or I-O mode"
      *> Table 2 of the OPEN statement: READ is permitted in the
      *> input and I-O modes, WRITE in the output and extend modes,
      *> REWRITE in the I-O mode; each permitted use succeeds (00)
      *> and a READ of a file open in the output mode ends 47.
      *> Sibling of the withdrawn 1985-GR-VII_4_3_4-4 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C147.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c1u47.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE " SQ-STATUS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-OUTPUT.
           OPEN OUTPUT SQ-FILE.
           DISPLAY "OPEN OUTPUT      " SQ-STATUS.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "OUTPUT WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-INPUT.
           OPEN INPUT SQ-FILE.
           DISPLAY "OPEN INPUT       " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "INPUT READ       " SQ-STATUS.
           CLOSE SQ-FILE.
       P-I-O.
           OPEN I-O SQ-FILE.
           DISPLAY "OPEN I-O         " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "I-O READ         " SQ-STATUS.
           MOVE "REC-0003" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "I-O REWRITE      " SQ-STATUS.
           CLOSE SQ-FILE.
       P-EXTEND.
           OPEN EXTEND SQ-FILE.
           DISPLAY "OPEN EXTEND      " SQ-STATUS.
           MOVE "REC-0005" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "EXTEND WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-MISUSE.
           OPEN OUTPUT SQ-FILE.
           READ SQ-FILE.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM W85C147.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-4-use-48-85
      *> rules: [1985-GR-VII.4.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR4: "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> Table 2 of the OPEN statement: READ is permitted in the
      *> input and I-O modes, WRITE in the output and extend modes,
      *> REWRITE in the I-O mode; each permitted use succeeds (00)
      *> and a WRITE to a file open in the input mode ends 48.
      *> Sibling of the withdrawn 1985-GR-VII_4_3_4-4 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C148.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c1u48.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE " SQ-STATUS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-OUTPUT.
           OPEN OUTPUT SQ-FILE.
           DISPLAY "OPEN OUTPUT      " SQ-STATUS.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "OUTPUT WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-INPUT.
           OPEN INPUT SQ-FILE.
           DISPLAY "OPEN INPUT       " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "INPUT READ       " SQ-STATUS.
           CLOSE SQ-FILE.
       P-I-O.
           OPEN I-O SQ-FILE.
           DISPLAY "OPEN I-O         " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "I-O READ         " SQ-STATUS.
           MOVE "REC-0003" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "I-O REWRITE      " SQ-STATUS.
           CLOSE SQ-FILE.
       P-EXTEND.
           OPEN EXTEND SQ-FILE.
           DISPLAY "OPEN EXTEND      " SQ-STATUS.
           MOVE "REC-0005" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "EXTEND WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-MISUSE.
           OPEN INPUT SQ-FILE.
           MOVE "REC-0002" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM W85C148.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-4-use-49-85
      *> rules: [1985-GR-VII.4.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR4: "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements"
      *> §1985:VII.1.3.5: "The execution of a REWRITE statement is
      *> attempted on a file not open in the I-O mode"
      *> Table 2 of the OPEN statement: READ is permitted in the
      *> input and I-O modes, WRITE in the output and extend modes,
      *> REWRITE in the I-O mode; each permitted use succeeds (00)
      *> and a REWRITE of a file open in the input mode ends 49.
      *> Sibling of the withdrawn 1985-GR-VII_4_3_4-4 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C149.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ-FILE ASSIGN TO "w85c1u49.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ-FILE.
       01  SQ-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  SQ-STATUS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ-FILE.
       SQ-ERR-1.
           DISPLAY "USE " SQ-STATUS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-OUTPUT.
           OPEN OUTPUT SQ-FILE.
           DISPLAY "OPEN OUTPUT      " SQ-STATUS.
           MOVE "REC-0001" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "OUTPUT WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-INPUT.
           OPEN INPUT SQ-FILE.
           DISPLAY "OPEN INPUT       " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "INPUT READ       " SQ-STATUS.
           CLOSE SQ-FILE.
       P-I-O.
           OPEN I-O SQ-FILE.
           DISPLAY "OPEN I-O         " SQ-STATUS.
           READ SQ-FILE.
           DISPLAY "I-O READ         " SQ-STATUS.
           MOVE "REC-0003" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "I-O REWRITE      " SQ-STATUS.
           CLOSE SQ-FILE.
       P-EXTEND.
           OPEN EXTEND SQ-FILE.
           DISPLAY "OPEN EXTEND      " SQ-STATUS.
           MOVE "REC-0005" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "EXTEND WRITE     " SQ-STATUS.
           CLOSE SQ-FILE.
       P-MISUSE.
           OPEN INPUT SQ-FILE.
           READ SQ-FILE.
           REWRITE SQ-REC.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM W85C149.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-5
      *> rules: [1985-GR-VII.4.3.4-5]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR5 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  SEQ-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "FIRST" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           READ SEQ-FILE AT END DISPLAY "EOF1".
           DISPLAY SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN I-O SEQ-FILE.
           READ SEQ-FILE AT END DISPLAY "EOF2".
           MOVE "AGAIN" TO SEQ-REC.
           REWRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           READ SEQ-FILE AT END DISPLAY "EOF3".
           DISPLAY SEQ-REC.
           CLOSE SEQ-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM OPENTST.
      *>--- test
      *> id: g85_f19_01
      *> rules: [1985-GR-VII.4.3.4-5, 1985-GR-VII.4.3.4-17, 1985-GR-VII.4.3.4-24]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR5 - one sequential file, SA, opened
      *> OUTPUT, INPUT, EXTEND, I-O and INPUT in one run unit, each
      *> re-OPEN after a CLOSE without REEL, UNIT or LOCK: every OPEN
      *> reports 00 and the records written survive each re-open.
      *> §1985:VII.4.3.4 GR17 - OPEN I-O places SB in the open mode
      *> for both input and output: READ then REWRITE succeed and the
      *> rewritten record is what a later INPUT open reads.
      *> §1985:VII.4.3.4 GR24 - a multi-file OPEN acts as one OPEN per
      *> file-name in the order written: OPEN OUTPUT SA SB and OPEN
      *> INPUT SA I-O SB give each file its own mode and status; OPEN
      *> INPUT XA XB on two absent non-optional files fails XA FIRST,
      *> so XA's USE procedure (which ends the run) is the only one
      *> entered. A reversed order would print USE XB instead.
      *> I-O status values: §1985:VII.1.3.5 (00 success, 10 at end,
      *> 35 a non-optional file not present on OPEN INPUT).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1901.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SA ASSIGN TO "F1901A"
               FILE STATUS IS SA-S.
           SELECT SB ASSIGN TO "F1901B"
               FILE STATUS IS SB-S.
           SELECT XA ASSIGN TO "F1901X"
               FILE STATUS IS XA-S.
           SELECT XB ASSIGN TO "F1901Y"
               FILE STATUS IS XB-S.
       DATA DIVISION.
       FILE SECTION.
       FD  SA
           LABEL RECORDS ARE STANDARD.
       01  SA-R PIC X(2).
       FD  SB
           LABEL RECORDS ARE STANDARD.
       01  SB-R PIC X(2).
       FD  XA
           LABEL RECORDS ARE STANDARD.
       01  XA-R PIC X(2).
       FD  XB
           LABEL RECORDS ARE STANDARD.
       01  XB-R PIC X(2).
       WORKING-STORAGE SECTION.
       01  SA-S PIC XX VALUE "99".
       01  SB-S PIC XX VALUE "99".
       01  XA-S PIC XX VALUE "99".
       01  XB-S PIC XX VALUE "99".
       PROCEDURE DIVISION.
       DECLARATIVES.
       XA-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON XA.
       XA-ERR-P.
           DISPLAY "USE XA " XA-S.
           EXIT PROGRAM.
       XB-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON XB.
       XB-ERR-P.
           DISPLAY "USE XB " XB-S.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT SA SB.
           DISPLAY "OPEN OUTPUT " SA-S " " SB-S.
           MOVE "A1" TO SA-R.
           WRITE SA-R.
           MOVE "B1" TO SB-R.
           WRITE SB-R.
           CLOSE SA SB.
           OPEN INPUT SA I-O SB.
           DISPLAY "OPEN INPUT I-O " SA-S " " SB-S.
           READ SA AT END DISPLAY "SA AT END".
           DISPLAY "SA " SA-R.
           READ SB AT END DISPLAY "SB AT END".
           DISPLAY "SB " SB-R.
           MOVE "B2" TO SB-R.
           REWRITE SB-R.
           DISPLAY "REWRITE SB " SB-S.
           CLOSE SA SB.
           OPEN EXTEND SA.
           DISPLAY "OPEN EXTEND " SA-S.
           MOVE "A2" TO SA-R.
           WRITE SA-R.
           CLOSE SA.
           OPEN I-O SA.
           DISPLAY "OPEN I-O " SA-S.
           READ SA AT END DISPLAY "SA AT END".
           DISPLAY "SA " SA-R.
           CLOSE SA.
           OPEN INPUT SA SB.
           DISPLAY "OPEN INPUT " SA-S " " SB-S.
           READ SA AT END DISPLAY "SA AT END".
           DISPLAY "SA " SA-R.
           READ SA AT END DISPLAY "SA AT END".
           DISPLAY "SA " SA-R.
           READ SA AT END DISPLAY "SA AT END " SA-S.
           READ SB AT END DISPLAY "SB AT END".
           DISPLAY "SB " SB-R.
           CLOSE SA SB.
           OPEN INPUT XA XB.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM G85F1901.
      *>--- test
      *> id: w85_l1_open_no_first_record
      *> rules: [1985-GR-VII.4.3.4-6, 1985-GR-VIII.4.4.4-6]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of l1_open_no_first_record,
      *>   whose rows are the later editions' successors of the
      *>   1985 rows named in `rules`.
      *>   §1985:VII.4.3.4 GR6 "Execution of the OPEN statement
      *>     does not obtain or release the first data record."
      *>   §1985:VIII.4.4.4 GR6 "Execution of the OPEN statement
      *>     does not obtain or release the first data record."
      *> ISO §2023:14.9.27.4 GR9 — "Execution of the OPEN statement does not
      *> obtain or release the first record."
      *> Two observable halves, one per verb of the rule.
      *> OBTAIN. FA holds REC001, REC002. If the OPEN had obtained the
      *> first record, the first READ after it would deliver REC002.
      *> It delivers REC001, and the second READ delivers REC002, so
      *> the OPEN consumed nothing. The third READ is the at end
      *> condition, '10' (§2023:9.1.13.4 GR1a) — the file really held two
      *> records, not three.
      *> RELEASE, on an EMPTY file. FB is opened OUTPUT and closed with
      *> no WRITE between. §2023:14.9.27.4 GR18: "After the creation of the
      *> file, the file contains no records" — the OPEN released none
      *> from the record area — so the first READ after re-opening it
      *> is immediately at end, '10'.
      *> RELEASE, on a NON-empty file. FA is opened EXTEND and closed
      *> with no WRITE between. Had that OPEN released a record, FA
      *> would now hold three; it still holds exactly REC001, REC002
      *> and then at end.
      *> Every OPEN below is on an available file or creates one, so
      *> each reports '00' (Table 18 + §2023:9.1.13.2 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN0985.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "l1opn09a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO "l1opn09b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 A-REC PIC X(6).
       FD FB.
       01 B-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 ST-A PIC XX.
       01 ST-B PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FA
           MOVE "REC001" TO A-REC
           WRITE A-REC
           MOVE "REC002" TO A-REC
           WRITE A-REC
           CLOSE FA
      *> GR9, "obtain".
           OPEN INPUT FA
           DISPLAY "OPEN=" ST-A
           READ FA AT END CONTINUE END-READ
           DISPLAY "FIRST=" A-REC
           READ FA AT END CONTINUE END-READ
           DISPLAY "SECOND=" A-REC
           READ FA AT END CONTINUE END-READ
           DISPLAY "AFTER=" ST-A
           CLOSE FA
      *> GR9, "release", on an empty file.
           OPEN OUTPUT FB
           DISPLAY "BOPEN=" ST-B
           CLOSE FB
           OPEN INPUT FB
           DISPLAY "BIN=" ST-B
           READ FB AT END CONTINUE END-READ
           DISPLAY "BREAD=" ST-B
           CLOSE FB
      *> GR9, "release", on a non-empty file.
           OPEN EXTEND FA
           DISPLAY "EXT=" ST-A
           CLOSE FA
           OPEN INPUT FA
           READ FA AT END CONTINUE END-READ
           DISPLAY "E1=" A-REC
           READ FA AT END CONTINUE END-READ
           DISPLAY "E2=" A-REC
           READ FA AT END CONTINUE END-READ
           DISPLAY "E3=" ST-A
           CLOSE FA
           EXIT PROGRAM.
       END PROGRAM L1OPN0985.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-7
      *> rules: [1985-GR-VII.4.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR7 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LBLTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO DISK1.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           LABEL RECORDS ARE STANDARD.
       01  TREC PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT TFILE.
           MOVE "LABELTEST1" TO TREC.
           WRITE TREC.
           CLOSE TFILE.
           OPEN INPUT TFILE.
           READ TFILE AT END DISPLAY "EOF".
           DISPLAY TREC.
           CLOSE TFILE.
           EXIT PROGRAM.
       END PROGRAM LBLTST.
      *>--- test
      *> id: 1985-GR-VII_4_3_4-9
      *> rules: [1985-GR-VII.4.3.4-9]
      *> accept: [85]
      *>---
      *> §1985:VII.4.3.4 GR9 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENNR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO TAPEDEV
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           LABEL RECORDS ARE STANDARD.
       01  TREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE WITH NO REWIND.
           MOVE "REC-A" TO TREC.
           WRITE TREC.
           CLOSE TFILE.
           OPEN INPUT TFILE REVERSED.
           READ TFILE AT END DISPLAY "NO RECORD".
           DISPLAY TREC.
           READ TFILE AT END DISPLAY "END".
           CLOSE TFILE.
           EXIT PROGRAM.
       END PROGRAM OPENNR.
      *>--- test
      *> id: 1985-SR-VII_4_3_3-1
      *> rules: [1985-SR-VII.4.3.3-1]
      *> portable: unverified
      *>---
      *> §1985:VII.4.3.3 SR1 (THE OPEN STATEMENT). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2210 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REVTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL REL-F ASSIGN TO RFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-F
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN INPUT REL-F REVERSED.
           CLOSE REL-F.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_4_3_3-2
      *> rules: [1985-SR-VII.4.3.3-2]
      *> portable: unverified
      *>---
      *> §1985:VII.4.3.3 SR2 (THE OPEN STATEMENT). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6814 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MFTEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO TAPE1.
           SELECT F2 ASSIGN TO TAPE2.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       FD  F2 LABEL RECORDS ARE STANDARD.
       01  R2 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN EXTEND F1.
           CLOSE F1.
           STOP RUN.
