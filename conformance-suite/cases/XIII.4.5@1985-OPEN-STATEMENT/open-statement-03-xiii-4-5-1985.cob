      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_4_5_4-18
      *> rules: [1985-GR-XIII.4.5.4-18]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.5.4 GR18 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSZ01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWOUT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 40 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           DISPLAY "CREATED " FS.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN EXTEND RPT-FILE.
           DISPLAY "REOPENED " FS.
           INITIATE RPT.
           GENERATE DTL.
           IF LINE-COUNTER = 1
               DISPLAY "GENERATED".
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "CLOSED " FS.
           EXIT PROGRAM.
       END PROGRAM RSZ01.
      *>--- test
      *> id: pb5819_record_sizes_kept_after_extend_85
      *> rules: [1985-GR-XIII.4.5.4-18]
      *> accept: [85]
      *>---
      *> kb/Work PB5819 (the ruling: kb/Work/PB5819/
      *> 2026-11-16-the-row-takes-a-test.md). §1985:XIII.4.5.4 GR18:
      *> "The minimum and maximum record sizes for a file are
      *> established at the time the file is created and must not
      *> subsequently be changed", so the sizes in force at the READ
      *> are those of the creation under RECORD CONTAINS 12, unchanged
      *> by the OPEN EXTEND, and §1985:VII.1.3.5 gives status 04 where
      *> "the length of the record being processed does not conform to
      *> the fixed file attributes for that file", 00 otherwise.
      *> The expected lines pass through two elements the text leaves
      *> to the implementor, each a documented determination: the
      *> report writer logical record structure (DOC-A.1-159: each
      *> line is its characters and a line end, which another
      *> description reads as fixed 12-byte blocks, DOC-A.1-146 (a)
      *> and (c')) and which fixed attributes an OPEN validates
      *> (DOC-A.1-129: no OPEN compares a record size on a sequential
      *> file); so OPEN OUTPUT, OPEN EXTEND and OPEN INPUT are 00, the
      *> three whole blocks READ 00, the residue of the three line
      *> ends READ 04 (6 bytes for CR LF, 3 for LF) and then the at
      *> end condition READ 10. A compiler that records the sizes at
      *> creation and wrongly changes them at the OPEN EXTEND breaks
      *> the rule and prints 04 on the three whole blocks; only the
      *> statuses are displayed, never the record area, so the
      *> expected output holds whatever the host's line end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5819RSZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT  ASSIGN TO "pb5819.dat" FILE STATUS IS FSR.
           SELECT SEQF ASSIGN TO "pb5819.dat" FILE STATUS IS FSS.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT RECORD CONTAINS 12 CHARACTERS
           REPORT IS RA.
       FD  SEQF RECORD CONTAINS 12 CHARACTERS.
       01  SREC PIC X(12).
       WORKING-STORAGE SECTION.
       77  FSR PIC XX.
       77  FSS PIC XX.
       77  N   PIC 99 VALUE 0.
       77  W   PIC X(12).
       REPORT SECTION.
       RD  RA.
       01  DA TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(12) SOURCE W.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT RPT.
           DISPLAY "OPEN OUTPUT " FSR.
           INITIATE RA.
           MOVE "111111111111" TO W. GENERATE DA.
           MOVE "222222222222" TO W. GENERATE DA.
           TERMINATE RA.
           CLOSE RPT.
           OPEN EXTEND RPT.
           DISPLAY "OPEN EXTEND " FSR.
           INITIATE RA.
           MOVE "333333333333" TO W. GENERATE DA.
           TERMINATE RA.
           CLOSE RPT.
           OPEN INPUT SEQF.
           DISPLAY "OPEN INPUT " FSS.
           PERFORM RD1 UNTIL FSS NOT = "00" AND FSS NOT = "04"
               OR N > 9.
           CLOSE SEQF.
           EXIT PROGRAM.
       RD1.
           READ SEQF AT END MOVE "10" TO FSS.
           ADD 1 TO N.
           DISPLAY "READ " FSS.
       END PROGRAM PB5819RSZ.
      *>--- test
      *> id: 1985-GR-XIII_4_5_4-2
      *> rules: [1985-GR-XIII.4.5.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.5.4 GR2 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWOPEN.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO PRINTER.
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  RPT-FILE
001000     REPORT IS RPT.
001100 REPORT SECTION.
001200 RD  RPT.
001300 01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
001400     05 COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     OPEN OUTPUT RPT-FILE.
001800     DISPLAY "OPENED".
001900     INITIATE RPT.
002000     GENERATE DETAIL-LINE.
002100     TERMINATE RPT.
002200     CLOSE RPT-FILE.
002300     DISPLAY "CLOSED".
002400     EXIT PROGRAM.
       END PROGRAM RWOPEN.
      *>--- test
      *> id: g85_bf37_04
      *> rules: [1985-GR-XIII.4.5.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.5.4 GR3 - the report file is opened before each
      * INITIATE of its report: first OPEN OUTPUT, then (after CLOSE,
      * GR4) OPEN EXTEND, the two modes §1985:XIII.4.4.4 GR2 names.
      * In each run the INITIATE, GENERATE and TERMINATE must work on
      * the open file:
      *   OUTPUT LC=1     detail at LINE-COUNTER 0 + 1 (no PAGE clause,
      *                   §1985:XIII.3.10.8 GR4d)
      *   EXTEND LC=1     the second INITIATE reset LINE-COUNTER
      * The read-back counts the tag bytes in the file (spaces and line
      * or page controls skipped): OUTPUT wrote "A", EXTEND appended
      * "B" after it (GR10), so
      *   TAGS 02 AB
      * A report run that wrote nothing into the file it was opened
      * on, or an EXTEND that lost the OUTPUT run's line, fails it.
      * Derivation: §1985:XIII.4.4.4 GR1b, §1985:XIII.3.10.8 GR4d and
      * GR6d, §1985:XIII.4.5.4 GR4 and GR10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3704.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "G85BF3704.RPT".
           SELECT CHK ASSIGN TO "G85BF3704.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT
           REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 9.
       01  WS-TAG  PIC X VALUE "A".
       01  WS-EOF  PIC X VALUE "N".
       01  WS-N    PIC 99 VALUE 0.
       01  WS-TAGS PIC X(10) VALUE SPACES.
       01  WS-LC-E PIC X.
       01  WS-N-E PIC Z9.
       REPORT SECTION.
       RD  R.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X SOURCE WS-TAG.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT.
           INITIATE R.
           GENERATE DL.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "OUTPUT LC=" WS-LC-E.
           TERMINATE R.
           CLOSE RPT.
           MOVE "B" TO WS-TAG.
           OPEN EXTEND RPT.
           INITIATE R.
           GENERATE DL.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "EXTEND LC=" WS-LC-E.
           TERMINATE R.
           CLOSE RPT.
           OPEN INPUT CHK.
           PERFORM READ-ONE UNTIL WS-EOF = "Y".
           CLOSE CHK.
           MOVE WS-N TO WS-N-E
           DISPLAY "TAGS " WS-N-E " " WS-TAGS (1:2).
           EXIT PROGRAM.
       READ-ONE.
           READ CHK
               AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               IF CHK-REC = "A" OR CHK-REC = "B"
                   ADD 1 TO WS-N
                   MOVE CHK-REC TO WS-TAGS (WS-N:1).
       END PROGRAM G85BF3704.
      *>--- test
      *> id: g85_f19_05
      *> rules: [1985-GR-XIII.4.5.4-4, 1985-GR-XIII.4.5.4-14, 1985-GR-XIII.4.5.4-17]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.5.4 GR4 - the report file RQ is opened OUTPUT,
      *> then EXTEND, then OUTPUT again in one run unit, each re-OPEN
      *> after a CLOSE without REEL, UNIT or LOCK; every OPEN succeeds
      *> (00) and a report is produced under each of the first two.
      *> §1985:XIII.4.5.4 GR14 - RP is an OPTIONAL report file that is
      *> absent: OPEN EXTEND creates it (05: §1985:VII.1.3.5, which
      *> GR16 makes the report file's I-O status) and the next OPEN
      *> EXTEND finds it present (00, not 05).
      *> §1985:XIII.4.5.4 GR17 - OPEN OUTPUT RQ EXTEND RP and OPEN
      *> EXTEND RQ RP give each file its own mode and status, as
      *> separate OPENs would; OPEN EXTEND RX RY on two absent
      *> non-optional report files fails RX FIRST (35), so RX's USE
      *> procedure, which ends the run, is the only one entered. A
      *> reversed order would print USE RY instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1905.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RQ ASSIGN TO "F1905R"
               FILE STATUS IS RQ-S.
           SELECT OPTIONAL RP ASSIGN TO "F1905P"
               FILE STATUS IS RP-S.
           SELECT RX ASSIGN TO "F1905X"
               FILE STATUS IS RX-S.
           SELECT RY ASSIGN TO "F1905Y"
               FILE STATUS IS RY-S.
       DATA DIVISION.
       FILE SECTION.
       FD  RQ
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT-F.
       FD  RP
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT-P.
       FD  RX
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT-X.
       FD  RY
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT-Y.
       WORKING-STORAGE SECTION.
       01  RQ-S PIC XX VALUE "99".
       01  RP-S PIC XX VALUE "99".
       01  RX-S PIC XX VALUE "99".
       01  RY-S PIC XX VALUE "99".
       REPORT SECTION.
       RD  RPT-F.
       01  DL-F TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RQ".
       RD  RPT-P.
       01  DL-P TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RP".
       RD  RPT-X.
       01  DL-X TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RX".
       RD  RPT-Y.
       01  DL-Y TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RY".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RX-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RX.
       RX-ERR-P.
           DISPLAY "USE RX " RX-S.
           EXIT PROGRAM.
       RY-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RY.
       RY-ERR-P.
           DISPLAY "USE RY " RY-S.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT RQ EXTEND RP.
           DISPLAY "OPEN OUTPUT EXTEND " RQ-S " " RP-S.
           INITIATE RPT-F.
           GENERATE DL-F.
           TERMINATE RPT-F.
           INITIATE RPT-P.
           GENERATE DL-P.
           TERMINATE RPT-P.
           CLOSE RQ RP.
           DISPLAY "CLOSE " RQ-S " " RP-S.
           OPEN EXTEND RQ RP.
           DISPLAY "OPEN EXTEND " RQ-S " " RP-S.
           INITIATE RPT-F.
           GENERATE DL-F.
           TERMINATE RPT-F.
           CLOSE RQ RP.
           OPEN OUTPUT RQ.
           DISPLAY "OPEN OUTPUT " RQ-S.
           CLOSE RQ.
           OPEN EXTEND RX RY.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM G85F1905.
