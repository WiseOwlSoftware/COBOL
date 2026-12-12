      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f20_03-io-use-85
      *> rules: [1985-GR-VII.4.7.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.7.4 GR1: "must be open in the output or extend
      *> mode at the time of the execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> A WRITE needs the file open in the output or extend mode: it
      *> succeeds in both (00) and a WRITE to a file open in the I-O
      *> mode ends 48.
      *> Sibling of the withdrawn g85_f20_03 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2003I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2003ui.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "OUTPUT-WRITE=" ST
           CLOSE F
           OPEN EXTEND F
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "EXTEND-WRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST
           CLOSE F
           OPEN I-O F
           MOVE "DDDD" TO F-REC
           WRITE F-REC
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM G85F2003I.
      *>--- test
      *> id: g85_f20_03-notopen-use-85
      *> rules: [1985-GR-VII.4.7.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.7.4 GR1: "must be open in the output or extend
      *> mode at the time of the execution of this statement"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> A WRITE needs the file open in the output or extend mode: it
      *> succeeds in both (00) and a WRITE to a file not open ends
      *> 48.
      *> Sibling of the withdrawn g85_f20_03 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2003N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85f2003un.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "OUTPUT-WRITE=" ST
           CLOSE F
           OPEN EXTEND F
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           DISPLAY "EXTEND-WRITE=" ST
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST " " F-REC
           READ F AT END DISPLAY "AT-END" END-READ
           DISPLAY "CHECK=" ST
           CLOSE F
           MOVE "XXXX" TO F-REC
           WRITE F-REC
           DISPLAY "UNREACHED"
           EXIT PROGRAM.
       END PROGRAM G85F2003N.
      *>--- test
      *> id: 1985-GR-VII_4_7_4-10
      *> rules: [1985-GR-VII.4.7.4-10]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR10 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTFAIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       ERR-PAR.
           DISPLAY "USE PROCEDURE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PAR.
           OPEN OUTPUT F1.
           MOVE "RECORD 1" TO R1.
           WRITE R1.
           DISPLAY "WRITE 1 " FS.
           CLOSE F1.
           OPEN INPUT F1.
           DISPLAY "OPEN INPUT " FS.
           MOVE "RECORD 2" TO R1.
           WRITE R1.
           DISPLAY "USE PROCEDURE NOT EXECUTED".
           EXIT PROGRAM.
       END PROGRAM WRTFAIL.
      *>--- test
      *> id: g85_bf21_02
      *> rules: [1985-GR-VII.4.7.4-12, 1985-GR-VII.4.7.4-13]
      *> accept: [85]
      *>---
      *> §1985:VII.4.7.4 GR12 - the successor relationship is set by
      *> the order of the WRITEs that create the file (DELTA, ALPHA,
      *> CHARLIE: not collating order), a REWRITE in place does not
      *> change it, and only records added at the end extend it: the
      *> "A" lines. A file that reorders on WRITE or moves a rewritten
      *> record fails.
      *> §1985:VII.4.7.4 GR13 - in extend mode WRITE adds records at the
      *> end as though in output mode, the first one (BRAVO) being the
      *> successor of the last record (CHARLIE): "A 4"; on an existing
      *> file with no records the extend WRITE gives the file its first
      *> record: the "B" lines. Overwriting from the start, or losing
      *> the old records, changes the "A" lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2102.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-A ASSIGN TO "BF2102A.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SEQ-B ASSIGN TO "BF2102B.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-A.
       01  A-REC                PIC X(8).
       FD  SEQ-B.
       01  B-REC                PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-CNT               PIC 9 VALUE 0.
       01  WS-EOF               PIC X VALUE "N".
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-A.
           MOVE "DELTA" TO A-REC.
           WRITE A-REC.
           MOVE "ALPHA" TO A-REC.
           WRITE A-REC.
           MOVE "CHARLIE" TO A-REC.
           WRITE A-REC.
           CLOSE SEQ-A.
           OPEN I-O SEQ-A.
           READ SEQ-A AT END DISPLAY "UNEXPECTED END 1".
           READ SEQ-A AT END DISPLAY "UNEXPECTED END 2".
           MOVE "ALPHA-RW" TO A-REC.
           REWRITE A-REC.
           CLOSE SEQ-A.
           OPEN EXTEND SEQ-A.
           MOVE "BRAVO" TO A-REC.
           WRITE A-REC.
           MOVE "ECHO" TO A-REC.
           WRITE A-REC.
           CLOSE SEQ-A.
           OPEN INPUT SEQ-A.
           MOVE 0 TO WS-CNT.
           MOVE "N" TO WS-EOF.
           PERFORM READ-A UNTIL WS-EOF = "Y".
           CLOSE SEQ-A.
           OPEN OUTPUT SEQ-B.
           CLOSE SEQ-B.
           OPEN EXTEND SEQ-B.
           MOVE "ONLY" TO B-REC.
           WRITE B-REC.
           CLOSE SEQ-B.
           OPEN INPUT SEQ-B.
           MOVE 0 TO WS-CNT.
           MOVE "N" TO WS-EOF.
           PERFORM READ-B UNTIL WS-EOF = "Y".
           CLOSE SEQ-B.
           EXIT PROGRAM.
       READ-A.
           READ SEQ-A
               AT END
                   MOVE "Y" TO WS-EOF
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "A END AFTER " WS-CNT-E
               NOT AT END
                   ADD 1 TO WS-CNT
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "A " WS-CNT-E " [" A-REC "]"
           END-READ.
       READ-B.
           READ SEQ-B
               AT END
                   MOVE "Y" TO WS-EOF
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "B END AFTER " WS-CNT-E
               NOT AT END
                   ADD 1 TO WS-CNT
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "B " WS-CNT-E " [" B-REC "]"
           END-READ.
       END PROGRAM G85BF2102.
      *>--- test
      *> id: pb5984_line_delimited_advancing_one_record_per_write_85
      *> rules: [1985-GR-VII.4.7.4-12, 1985-GR-VII.4.7.4-16, 1985-GR-VII.2.6.3-2, 1985-GR-VII.2.8.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5984 - a WRITE with an ADVANCING phrase to a file
      *> whose records the line delimiter frames (RECORD DELIMITER IS
      *> LINE-SEQUENTIAL) releases one record and nothing else at
      *> COBOL-85: the file reads back as exactly the records written.
      *> The rules, checked with cite.py:
      *> - §1985:VII.4.7.4 GR12: "The successor relationship of a
      *>   sequential file is established by the order of execution of
      *>   WRITE statements when the file is created."
      *> - §1985:VII.2.6.3 GR2: "a record is identified by a
      *>   predecessor-successor relationship established when the
      *>   record is placed into the file".
      *> - §1985:VII.4.7.4 GR16: the ADVANCING phrase allows "control of
      *>   the vertical positioning of each line on a representation of
      *>   a printed page", and no phrase acts as AFTER ADVANCING 1
      *>   LINE; it releases no record.
      *> - §1985:VII.2.8.4 GR1: the delimiter method "will not be
      *>   reflected in the record area or the record size used within
      *>   the program", so no blank line, form feed or carriage return
      *>   reaches a record. The positioning has no image on this
      *>   medium (docs/conformance/7/DOC-A.1-150.md).
      *> Three passes write three records each: AFTER 1, AFTER 2 and no
      *> phrase; BEFORE 1, BEFORE 2, BEFORE 1; AFTER 0, AFTER PAGE,
      *> BEFORE PAGE (a fourth, BEFORE 0). EXPECTED: every WRITE 00,
      *> and each pass reads back its records alone, in WRITE order,
      *> each 00 with its own size, then the count (3, 3 and 4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5984A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5984A.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON RL.
       01  R           PIC X(20).
       WORKING-STORAGE SECTION.
       01  FS          PIC XX.
       01  RL          PIC 99.
       01  N           PIC 9.
       01  EOFF        PIC X.
       01  RL-E PIC Z9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "ALPHA" TO R. MOVE 5 TO RL.
           WRITE R AFTER ADVANCING 1 LINE.
           DISPLAY "W " FS.
           MOVE "BRAVO" TO R. MOVE 5 TO RL.
           WRITE R AFTER ADVANCING 2 LINES.
           DISPLAY "W " FS.
           MOVE "CHARLIE" TO R. MOVE 7 TO RL.
           WRITE R.
           DISPLAY "W " FS.
           CLOSE F.
           PERFORM READ-BACK.
           OPEN OUTPUT F.
           MOVE "DELTA" TO R. MOVE 5 TO RL.
           WRITE R BEFORE ADVANCING 1 LINE.
           DISPLAY "W " FS.
           MOVE "ECHO" TO R. MOVE 4 TO RL.
           WRITE R BEFORE ADVANCING 2 LINES.
           DISPLAY "W " FS.
           MOVE "FOXTROT" TO R. MOVE 7 TO RL.
           WRITE R BEFORE ADVANCING 1 LINE.
           DISPLAY "W " FS.
           CLOSE F.
           PERFORM READ-BACK.
           OPEN OUTPUT F.
           MOVE "GOLF" TO R. MOVE 4 TO RL.
           WRITE R AFTER ADVANCING 0 LINES.
           DISPLAY "W " FS.
           MOVE "HOTEL" TO R. MOVE 5 TO RL.
           WRITE R AFTER ADVANCING PAGE.
           DISPLAY "W " FS.
           MOVE "INDIA" TO R. MOVE 5 TO RL.
           WRITE R BEFORE ADVANCING PAGE.
           DISPLAY "W " FS.
           MOVE "JULIET" TO R. MOVE 6 TO RL.
           WRITE R BEFORE ADVANCING 0 LINES.
           DISPLAY "W " FS.
           CLOSE F.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       READ-BACK.
           MOVE 0 TO N.
           MOVE "N" TO EOFF.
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
       END PROGRAM P5984A.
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
