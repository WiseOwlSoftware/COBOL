      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5984_line_delimited_linage_one_record_per_write_85
      *> rules: [1985-GR-VII.4.7.4-12, 1985-GR-VII.4.7.4-18, 1985-GR-VII.3.7.4-9, 1985-GR-VII.2.8.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5984 - the LINAGE twin of
      *> pb5984_line_delimited_advancing_one_record_per_write_85: on a
      *> file whose records the line delimiter frames (RECORD DELIMITER
      *> IS LINE-SEQUENTIAL) the logical page has no image on the
      *> medium at COBOL-85, but LINAGE-COUNTER and the end-of-page
      *> conditions still follow it. The rules, checked with cite.py:
      *> - §1985:VII.4.7.4 GR12: the successor relationship "is
      *>   established by the order of execution of WRITE statements",
      *>   so the file reads back as the four records written, no
      *>   margin or page-fill line among them.
      *> - §1985:VII.3.7.4 GR9d: the counter is "set to one at the time
      *>   an OPEN statement with the OUTPUT phrase is executed"; GR9c.3
      *>   adds one for a WRITE with no ADVANCING phrase, GR9c.2 adds
      *>   the ADVANCING amount, GR9c.1 resets it to one for ADVANCING
      *>   PAGE and GR9c.4 when the device is repositioned to the next
      *>   logical page.
      *> - §1985:VII.4.7.4 GR18: an END-OF-PAGE imperative runs when the
      *>   counter reaches the footing; the automatic page overflow
      *>   paragraph after it runs it when a WRITE cannot be
      *>   accommodated in the page body.
      *> LINAGE 3, FOOTING 2. EXPECTED: the plain WRITE takes the
      *> counter from 1 to 2, the footing (EOP 1, LC 2); AFTER 2 would
      *> make 4 > 3, a page overflow (EOP 2, LC 1); AFTER PAGE resets
      *> it (LC 1, no phrase); BEFORE 3 overflows again (EOP 4, LC 1).
      *> Every WRITE 00; the read-back is the four records, 00, sizes
      *> 5, 5, 7, 5, then N 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5984L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5984L.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON RL
           LINAGE IS 3 LINES WITH FOOTING AT 2
               LINES AT TOP 1 LINES AT BOTTOM 1.
       01  R           PIC X(20).
       WORKING-STORAGE SECTION.
       01  FS          PIC XX.
       01  RL          PIC 99.
       01  N           PIC 9 VALUE 0.
       01  EOFF        PIC X VALUE "N".
       01  RL-E PIC Z9.
       01  N-E PIC X.
       01  LINAGE-COUNTER-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ALPHA" TO R. MOVE 5 TO RL.
           WRITE R AT END-OF-PAGE
           DISPLAY "EOP 1".
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "W " FS " LC " LINAGE-COUNTER-E.
           MOVE "BRAVO" TO R. MOVE 5 TO RL.
           WRITE R AFTER ADVANCING 2 LINES
               AT END-OF-PAGE
               DISPLAY "EOP 2".
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "W " FS " LC " LINAGE-COUNTER-E.
           MOVE "CHARLIE" TO R. MOVE 7 TO RL.
           WRITE R AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "W " FS " LC " LINAGE-COUNTER-E.
           MOVE "DELTA" TO R. MOVE 5 TO RL.
           WRITE R BEFORE ADVANCING 3 LINES
               AT END-OF-PAGE
               DISPLAY "EOP 4".
           MOVE LINAGE-COUNTER TO LINAGE-COUNTER-E
           DISPLAY "W " FS " LC " LINAGE-COUNTER-E.
           CLOSE F.
           OPEN INPUT F.
           PERFORM UNTIL EOFF = "Y"
               MOVE SPACES TO R
               READ F AT END MOVE "Y" TO EOFF
               NOT AT END
                   ADD 1 TO N
                   MOVE RL TO RL-E
                   DISPLAY FS " " RL-E " [" R "]"
               END-READ
           END-PERFORM.
           CLOSE F.
           MOVE N TO N-E
           DISPLAY "N " N-E.
           EXIT PROGRAM.
       END PROGRAM P5984L.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-13
      *> rules: [1985-GR-VII.4.7.4-13]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR13 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. WREXT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT OUT-FILE ASSIGN TO OUTFILE
000700         ORGANIZATION IS SEQUENTIAL.
000800 DATA DIVISION.
000900 FILE SECTION.
001000 FD  OUT-FILE.
001100 01  OUT-REC PIC X(10).
001200 WORKING-STORAGE SECTION.
001300 77  WS-EOF PIC X VALUE "N".
001400 PROCEDURE DIVISION.
001500 MAIN-PARA.
001600     OPEN OUTPUT OUT-FILE.
001700     MOVE "FIRST" TO OUT-REC.
001800     WRITE OUT-REC.
001900     MOVE "SECOND" TO OUT-REC.
002000     WRITE OUT-REC.
002100     CLOSE OUT-FILE.
002200     OPEN EXTEND OUT-FILE.
002300     MOVE "THIRD" TO OUT-REC.
002400     WRITE OUT-REC.
002500     MOVE "FOURTH" TO OUT-REC.
002600     WRITE OUT-REC.
002700     CLOSE OUT-FILE.
002800     OPEN INPUT OUT-FILE.
002900     PERFORM READ-PARA UNTIL WS-EOF = "Y".
003000     CLOSE OUT-FILE.
003100     EXIT PROGRAM.
003200 READ-PARA.
003300     READ OUT-FILE AT END MOVE "Y" TO WS-EOF.
003400     IF WS-EOF = "N" DISPLAY OUT-REC.
       END PROGRAM WREXT.
      *>--- test
      *> id: pb5683_print_close_ends_the_line_85
      *> rules: [1985-GR-VII.4.7.4-13]
      *> accept: [85]
      *> output-file: {name: pb5683p.dat, expected: pb5683_print_close_ends_the_line_85.exp}
      *>---
      *> kb/Work PB5683, the ruling on the row (kb/Work/PB5683/
      *> 2026-11-16-ruling-extend-after-close.md). §1985:VII.4.7.4 GR13:
      *> a WRITE to a file open in the extend mode adds records "as
      *> though the file were open in the output mode", so AA, BB and
      *> CC are in that order; where a line stands is the form of "a
      *> representation of a printed page" (GR16), the implementor's.
      *> The determination D-PRINT-CLOSE-ENDS-THE-LINE gives the bytes:
      *> each WRITE AFTER ADVANCING 1 LINE puts one line end before its
      *> line and leaves the line open, and the CLOSE ends that line
      *> (one line end), so the file is an empty first line, AA, BB, an
      *> empty line, CC: inside one OPEN one line end lies between two
      *> lines, across the CLOSE and the OPEN EXTEND two. The harness
      *> compares the file with LF line ends and the trailing line end
      *> trimmed, so the expected content holds on every host. A
      *> runtime whose CLOSE left the line open shows no empty line
      *> before CC; one whose OPEN EXTEND began a new page or line on
      *> its own shows two. Each OPEN, WRITE and CLOSE is status 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5683PCL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "pb5683p.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GS.
       DATA DIVISION.
       FILE SECTION.
       FD G LABEL RECORDS ARE STANDARD.
       01 G-R PIC X(2).
       WORKING-STORAGE SECTION.
       01 GS PIC XX.
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT G.
           DISPLAY "OPEN OUTPUT " GS.
           MOVE "AA" TO G-R. WRITE G-R AFTER ADVANCING 1 LINE.
           MOVE "BB" TO G-R. WRITE G-R AFTER ADVANCING 1 LINE.
           DISPLAY "WRITE " GS.
           CLOSE G.
           DISPLAY "CLOSE " GS.
           OPEN EXTEND G.
           DISPLAY "OPEN EXTEND " GS.
           MOVE "CC" TO G-R. WRITE G-R AFTER ADVANCING 1 LINE.
           DISPLAY "WRITE " GS.
           CLOSE G.
           DISPLAY "CLOSE " GS.
           EXIT PROGRAM.
       END PROGRAM PB5683PCL.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-16
      *> rules: [1985-GR-VII.4.7.4-16]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR16 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-CR SYM-LF
               ARE 14 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LN-FILE ASSIGN TO "w85c5-l.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PR-FILE ASSIGN TO "w85c5-p.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RD-FILE ASSIGN TO "w85c5-p.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  LN-FILE LINAGE IS 10 LINES.
       01  LN-REC PIC X(3).
       FD  PR-FILE.
       01  PR-REC PIC X(3).
       FD  RD-FILE.
       01  RD-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-TWO PIC 9 VALUE 2.
       01  WS-ZERO PIC 9 VALUE 0.
       01  WS-ONE PIC 9 VALUE 1.
       01  WS-LC PIC 99.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(6) VALUE SPACES.
       01  WS-PTR PIC 99 VALUE 1.
       01  WS-LINE-NO PIC 99 VALUE 1.
       01  WS-LC-E PIC Z9.
       01  WS-LINE-NO-E PIC Z9.
       PROCEDURE DIVISION.
       P-LINAGE.
           OPEN OUTPUT LN-FILE.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "OPEN OUTPUT              LC " WS-LC-E.
           MOVE "AAA" TO LN-REC.
           WRITE LN-REC AFTER ADVANCING 3 LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER ADVANCING 3 LINES  LC " WS-LC-E.
           MOVE "BBB" TO LN-REC.
           WRITE LN-REC BEFORE ADVANCING 2 LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE ADVANCING 2 LINES LC " WS-LC-E.
           MOVE "CCC" TO LN-REC.
           WRITE LN-REC AFTER ADVANCING 0 LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER ADVANCING 0 LINES  LC " WS-LC-E.
           MOVE "DDD" TO LN-REC.
           WRITE LN-REC BEFORE ADVANCING WS-TWO LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE ADVANCING WS-TWO  LC " WS-LC-E.
           MOVE "EEE" TO LN-REC.
           WRITE LN-REC AFTER ADVANCING WS-ZERO LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER ADVANCING WS-ZERO  LC " WS-LC-E.
           MOVE "FFF" TO LN-REC.
           WRITE LN-REC.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "NO ADVANCING PHRASE      LC " WS-LC-E.
           MOVE "GGG" TO LN-REC.
           WRITE LN-REC AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER ADVANCING PAGE     LC " WS-LC-E.
           MOVE "HHH" TO LN-REC.
           WRITE LN-REC BEFORE ADVANCING 4 LINES.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE ADVANCING 4 LINES LC " WS-LC-E.
           MOVE "III" TO LN-REC.
           WRITE LN-REC BEFORE ADVANCING PAGE.
           MOVE LINAGE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE ADVANCING PAGE    LC " WS-LC-E.
           CLOSE LN-FILE.
       P-PRINT.
           OPEN OUTPUT PR-FILE.
           MOVE "AAA" TO PR-REC.
           WRITE PR-REC BEFORE ADVANCING 2 LINES.
           MOVE "BBB" TO PR-REC.
           WRITE PR-REC BEFORE ADVANCING WS-ONE LINE.
           MOVE "CCC" TO PR-REC.
           WRITE PR-REC AFTER ADVANCING 1 LINE.
           MOVE "DDD" TO PR-REC.
           WRITE PR-REC AFTER ADVANCING 3 LINES.
           MOVE "EEE" TO PR-REC.
           WRITE PR-REC.
           CLOSE PR-FILE.
       P-SHOW.
           OPEN INPUT RD-FILE.
           PERFORM P-SHOW-CHAR UNTIL WS-EOF = "Y".
           CLOSE RD-FILE.
           IF WS-PTR > 1
               PERFORM P-SHOW-LINE.
           EXIT PROGRAM.
       P-SHOW-CHAR.
           READ RD-FILE
               AT END MOVE "Y" TO WS-EOF
           END-READ.
           IF WS-EOF = "N"
               IF RD-REC = SYM-LF
                   PERFORM P-SHOW-LINE
               ELSE
                   IF RD-REC NOT = SYM-CR
                       STRING RD-REC DELIMITED BY SIZE INTO WS-LINE
                           WITH POINTER WS-PTR.
       P-SHOW-LINE.
           MOVE WS-LINE-NO TO WS-LINE-NO-E
           DISPLAY "PRINT LINE " WS-LINE-NO-E " [" WS-LINE "]".
           ADD 1 TO WS-LINE-NO.
           MOVE SPACES TO WS-LINE.
           MOVE 1 TO WS-PTR.
       END PROGRAM W85C5.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-16-external
      *> rules: [1985-GR-VII.4.7.4-16]
      *> accept: [85]
      *>---
      *> kb/Work PB5570 -- §1985:VII.4.7.4 GR16: a WRITE without the
      *> ADVANCING phrase acts as AFTER ADVANCING 1 LINE, also for an
      *> EXTERNAL file whose ADVANCING WRITE is in ANOTHER program of
      *> the run unit (one connector per run unit, so one print file).
      *>   python scripts/spec/cite.py --check "§1985:VII.4.7.4 GR16"
      *>   "If the ADVANCING phrase is not used, automatic advancing
      *>   will be provided by the implementor to act as if the user
      *>   had specified AFTER ADVANCING 1 LINE."        -> OK
      *> EXTA writes P1 and P2 plain, EXTB writes A2 AFTER ADVANCING 2
      *> LINES, EXTA writes P3 plain. Each record is preceded by its
      *> advance (1, 1, 2, 1 lines) and CLOSE ends the last line, so
      *> the file is LF P1 LF P2 LF LF A2 LF P3 LF: lines "", P1, P2,
      *> "", A2, P3. A file whose P1 and P2 share a line fails GR16.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5570A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-CR SYM-LF
               ARE 14 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P-FILE ASSIGN TO "pb5570a.prt".
           SELECT RD-FILE ASSIGN TO "pb5570a.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  P-FILE IS EXTERNAL.
       01  P-REC PIC X(4).
       FD  RD-FILE.
       01  RD-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(4) VALUE SPACES.
       01  WS-PTR PIC 99 VALUE 1.
       01  WS-LINE-NO PIC 99 VALUE 1.
       01  WS-LINE-NO-E PIC Z9.
       PROCEDURE DIVISION.
       P-PRINT.
           OPEN OUTPUT P-FILE.
           MOVE "P1" TO P-REC.
           WRITE P-REC.
           MOVE "P2" TO P-REC.
           WRITE P-REC.
           CALL "PB5570B".
           MOVE "P3" TO P-REC.
           WRITE P-REC.
           CLOSE P-FILE.
       P-SHOW.
           OPEN INPUT RD-FILE.
           PERFORM P-SHOW-CHAR UNTIL WS-EOF = "Y".
           CLOSE RD-FILE.
           IF WS-PTR > 1
               PERFORM P-SHOW-LINE.
           EXIT PROGRAM.
       P-SHOW-CHAR.
           READ RD-FILE
               AT END MOVE "Y" TO WS-EOF
           END-READ.
           IF WS-EOF = "N"
               IF RD-REC = SYM-LF
                   PERFORM P-SHOW-LINE
               ELSE
                   IF RD-REC NOT = SYM-CR
                       STRING RD-REC DELIMITED BY SIZE INTO WS-LINE
                           WITH POINTER WS-PTR.
       P-SHOW-LINE.
           MOVE WS-LINE-NO TO WS-LINE-NO-E
           DISPLAY "PRINT LINE " WS-LINE-NO-E " [" WS-LINE "]".
           ADD 1 TO WS-LINE-NO.
           MOVE SPACES TO WS-LINE.
           MOVE 1 TO WS-PTR.
       END PROGRAM PB5570A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5570B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P-FILE ASSIGN TO "pb5570a.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P-FILE IS EXTERNAL.
       01  P-REC PIC X(4).
       PROCEDURE DIVISION.
       B-PARA.
           MOVE "A2" TO P-REC.
           WRITE P-REC AFTER ADVANCING 2 LINES.
           EXIT PROGRAM.
       END PROGRAM PB5570B.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-16-plain-first
      *> rules: [1985-GR-VII.4.7.4-16]
      *> accept: [85]
      *>---
      *> kb/Work PB5201 -- §1985:VII.4.7.4 GR16: a WRITE without the
      *> ADVANCING phrase acts as AFTER ADVANCING 1 LINE, including the
      *> plain WRITEs that come BEFORE the first WRITE of the same file
      *> that names the phrase.
      *>   python scripts/spec/cite.py --check "§1985:VII.4.7.4 GR16"
      *>   "If the ADVANCING phrase is not used, automatic advancing
      *>   will be provided by the implementor to act as if the user
      *>   had specified AFTER ADVANCING 1 LINE."        -> OK
      *> Whether the file supports vertical positioning is the
      *> implementor's determination (docs/CONFORMANCE.md section 4):
      *> a file the program writes with ADVANCING on
      *> any WRITE is a print file from its OPEN.
      *>   PR-FILE: plain AAA, plain BBB, then AFTER ADVANCING 1 LINE
      *>   CCC. Each record is preceded by one line advance (GR16,
      *>   GR14 AFTER), so the file is LF AAA LF BBB LF CCC and CLOSE
      *>   ends the last line: lines "", AAA, BBB, CCC. A file whose
      *>   first two records share a line (AAABBB) fails the first
      *>   rule; one with no leading advance fails GR16 for AAA.
      *>   TX-FILE: plain WRITEs only, no WRITE of it names ADVANCING,
      *>   so nothing positions it and its two records are adjacent:
      *>   read back through a six-character record, AAABBB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5201A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-CR SYM-LF
               ARE 14 11.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PR-FILE ASSIGN TO "pb5201a-p.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RD-FILE ASSIGN TO "pb5201a-p.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT TX-FILE ASSIGN TO "pb5201a-t.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT TR-FILE ASSIGN TO "pb5201a-t.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PR-FILE.
       01  PR-REC PIC X(3).
       FD  RD-FILE.
       01  RD-REC PIC X.
       FD  TX-FILE.
       01  TX-REC PIC X(3).
       FD  TR-FILE.
       01  TR-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(6) VALUE SPACES.
       01  WS-PTR PIC 99 VALUE 1.
       01  WS-LINE-NO PIC 99 VALUE 1.
       01  WS-LINE-NO-E PIC Z9.
       PROCEDURE DIVISION.
       P-PRINT.
           OPEN OUTPUT PR-FILE.
           MOVE "AAA" TO PR-REC.
           WRITE PR-REC.
           MOVE "BBB" TO PR-REC.
           WRITE PR-REC.
           MOVE "CCC" TO PR-REC.
           WRITE PR-REC AFTER ADVANCING 1 LINE.
           CLOSE PR-FILE.
       P-TEXT.
           OPEN OUTPUT TX-FILE.
           MOVE "AAA" TO TX-REC.
           WRITE TX-REC.
           MOVE "BBB" TO TX-REC.
           WRITE TX-REC.
           CLOSE TX-FILE.
           OPEN INPUT TR-FILE.
           READ TR-FILE AT END DISPLAY "TEXT EMPTY".
           DISPLAY "TEXT [" TR-REC "]".
           CLOSE TR-FILE.
       P-SHOW.
           OPEN INPUT RD-FILE.
           PERFORM P-SHOW-CHAR UNTIL WS-EOF = "Y".
           CLOSE RD-FILE.
           IF WS-PTR > 1
               PERFORM P-SHOW-LINE.
           EXIT PROGRAM.
       P-SHOW-CHAR.
           READ RD-FILE
               AT END MOVE "Y" TO WS-EOF
           END-READ.
           IF WS-EOF = "N"
               IF RD-REC = SYM-LF
                   PERFORM P-SHOW-LINE
               ELSE
                   IF RD-REC NOT = SYM-CR
                       STRING RD-REC DELIMITED BY SIZE INTO WS-LINE
                           WITH POINTER WS-PTR.
       P-SHOW-LINE.
           MOVE WS-LINE-NO TO WS-LINE-NO-E
           DISPLAY "PRINT LINE " WS-LINE-NO-E " [" WS-LINE "]".
           ADD 1 TO WS-LINE-NO.
           MOVE SPACES TO WS-LINE.
           MOVE 1 TO WS-PTR.
       END PROGRAM PB5201A.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-17
      *> rules: [1985-GR-VII.4.7.4-17]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR17 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO PRTFILE
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 5 LINES WITH FOOTING AT 4.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 0.
       01  W-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           PERFORM WRITE-PARA 3 TIMES.
           CLOSE PRT-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       WRITE-PARA.
           ADD 1 TO W.
           MOVE "LINE" TO PRT-REC.
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE
               MOVE W TO W-E
               DISPLAY "EOP ON WRITE " W-E.
       END PROGRAM EOPTEST.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-18
      *> rules: [1985-GR-VII.4.7.4-18]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR18 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-FILE ASSIGN TO "w85c6-f.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT N-FILE ASSIGN TO "w85c6-n.prt"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS N-STATUS.
           SELECT X-FILE ASSIGN TO "w85c6-x.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F-FILE LINAGE IS 5 LINES WITH FOOTING AT 4.
       01  F-REC PIC X(4).
       FD  N-FILE LINAGE IS 5 LINES WITH FOOTING AT 4.
       01  N-REC PIC X(4).
       FD  X-FILE LINAGE IS 5 LINES.
       01  X-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  N-STATUS PIC XX VALUE "??".
       01  USE-COUNT PIC 9 VALUE ZERO.
       01  WS-N PIC 9 VALUE ZERO.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       01  USE-COUNT-E PIC X.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       N-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON N-FILE.
       N-ERR-1.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE PROCEDURE STATUS " N-STATUS.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-MAIN.
           OPEN OUTPUT F-FILE.
           MOVE LINAGE-COUNTER OF F-FILE TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "F OPEN                    LC " WS-LC-E.
           PERFORM P-F-AFTER-1 7 TIMES.
           PERFORM P-F-BEFORE-2 2 TIMES.
           CLOSE F-FILE.
           MOVE ZERO TO WS-N.
           OPEN OUTPUT N-FILE.
           PERFORM P-N 6 TIMES.
           CLOSE N-FILE.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "N USE PROCEDURE RAN " USE-COUNT-E " TIMES".
           MOVE ZERO TO WS-N.
           OPEN OUTPUT X-FILE.
           PERFORM P-X 6 TIMES.
           CLOSE X-FILE.
           EXIT PROGRAM.
       P-F-AFTER-1.
           ADD 1 TO WS-N.
           MOVE "FFFF" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " END-OF-PAGE     LC "
                       WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " NOT END-OF-PAGE LC "
                       WS-LC-E
           END-WRITE.
       P-F-BEFORE-2.
           ADD 1 TO WS-N.
           MOVE "GGGG" TO F-REC.
           WRITE F-REC BEFORE ADVANCING 2 LINES
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " END-OF-PAGE     LC "
                       WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " NOT END-OF-PAGE LC "
                       WS-LC-E
           END-WRITE.
       P-N.
           ADD 1 TO WS-N.
           MOVE "NNNN" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER OF N-FILE TO WS-LC.
           MOVE WS-N TO WS-N-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "N WRITE " WS-N-E " STATUS " N-STATUS " LC " WS-LC-E.
       P-X.
           ADD 1 TO WS-N.
           MOVE "XXXX" TO X-REC.
           WRITE X-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF X-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "X WRITE " WS-N-E " END-OF-PAGE     LC "
                       WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF X-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "X WRITE " WS-N-E " NOT END-OF-PAGE LC "
                       WS-LC-E
           END-WRITE.
       END PROGRAM W85C6.
      *>--- test
      *> id: w85_l1c37_write_same_record_area
      *> rules: [1985-GR-VII.4.7.4-2, 1985-GR-VIII.4.9.4-2]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1c37_write_same_record_area, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:VII.4.7.4 GR2 "The logical record released by the
      *>     successful execution of the WRITE statement is no"
      *>   §1985:VIII.4.9.4 GR2 "The logical record released by
      *>     the successful execution of the WRITE statement is
      *>     no"
      *> ISO §2023:14.9.51.4 GR4 + GR9 — after WRITE the record stays
      *>   available through a SAME RECORD AREA peer, and the FROM
      *>   operand is untouched
      *> GR4: "The logical record released by the successful execution
      *>   of the WRITE statement is no longer available in the record
      *>   area unless the file-name associated with record-name-1 is
      *>   specified in a SAME RECORD AREA clause. The logical record is
      *>   also available as a record of other files referenced in the
      *>   same SAME RECORD AREA clause as the associated output file,
      *>   as well as the file associated with record-name-1."
      *>   cite.py --check 14.9.51.4 "The logical record is also
      *>   available as a record of other files referenced in the same
      *>   SAME RECORD AREA clause as the associated output file, as
      *>   well as the file associated with record-name-1"
      *>   -> OK  §2023:14.9.51.4 GR4  (General rules)
      *> GR9: "After the successful execution of a WRITE statement, the
      *>   information in the area referenced by identifier-1 is
      *>   available, provided that identifier-1 is not one or part of
      *>   one of the record descriptions subordinate to the
      *>   file-description ..."
      *>   cite.py --check 14.9.51.4 "the information in the area
      *>   referenced by identifier-1 is available, provided that
      *>   identifier-1 is not one or part of one of the record
      *>   descriptions subordinate to the file-description"
      *>   -> OK  §2023:14.9.51.4 GR9  (General rules)
      *> DERIVATION. F1 and F2 share one record area (SAME RECORD AREA
      *> FOR F1 F2), both open OUTPUT.
      *>   WRITE R1 FROM WS-SRC ("ABCDEFGH"): GR5 a) moves it to R1,
      *>   the record is released; WS-SRC is a working-storage item, so
      *>   GR9 keeps it available              -> "SRC ABCDEFGH"
      *>   GR4: the released record remains available as R1 (the file
      *>   of record-name-1)                    -> "R1 ABCDEFGH"
      *>   and as F2's record R2, split 4|4     -> "R2 ABCD|EFGH"
      *>   A second WRITE R1 FROM WS-XY ("XY"): GR5 a) pads to
      *>   "XY      "; the peer shows it too     -> "R2 XY  |    "
      *>   (an identifier: FROM literal-1 is a COBOL-2002 addition,
      *>   refused at 85 - kb/Work PB2650)
      *> The "no longer available" half of GR4 (a file WITHOUT the
      *> clause) leaves the area's content undefined and is not pinned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C37F85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C37F1.DAT".
           SELECT F2 ASSIGN TO "L1C37F2.DAT".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
           05 R1-X PIC X(8).
       FD F2.
       01 R2.
           05 R2-A PIC X(4).
           05 R2-B PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(8) VALUE "ABCDEFGH".
       01 WS-XY  PIC X(2) VALUE "XY".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1 F2
           WRITE R1 FROM WS-SRC
           DISPLAY "SRC " WS-SRC
           DISPLAY "R1 " R1-X
           DISPLAY "R2 " R2-A "|" R2-B
           WRITE R1 FROM WS-XY
           DISPLAY "R2 " R2-A "|" R2-B
           CLOSE F1 F2
           EXIT PROGRAM.
       END PROGRAM L1C37F85.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-3
      *> rules: [1985-GR-VII.4.7.4-3]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR3 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISKFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  REC1 PIC 9(5).
       WORKING-STORAGE SECTION.
       01  SRC1 PIC 9(3) VALUE 42.
       01  SRC2 PIC 9(7) VALUE 1234567.
       01  REC1-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           WRITE REC1 FROM SRC1.
           WRITE REC1 FROM SRC2.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           MOVE REC1 TO REC1-E
           DISPLAY REC1-E.
           READ F1 AT END DISPLAY "EOF".
           MOVE REC1 TO REC1-E
           DISPLAY REC1-E.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM WRFROM.
