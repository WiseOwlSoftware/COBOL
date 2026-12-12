      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f18_03
      *> rules: [1985-GR-VII.3.8.4-8, 1985-GR-VII.3.8.4-9, 1985-GR-VII.3.8.4-11]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.3.8.4 GR8 - with DEPENDING ON data-name-1, the
      *> record's number of character positions is placed in it
      *> before each RELEASE, REWRITE and WRITE; GR10 a makes that
      *> content the length released, rewritten or written.
      *> §1985:VII.3.8.4 GR9 - RELEASE, REWRITE and WRITE do not
      *> alter data-name-1, nor does a failed REWRITE (RX 06).
      *> §1985:VII.3.8.4 GR11 - after a successful READ or RETURN,
      *> data-name-1 is the length of the record just read (it is
      *> zeroed before each READ and RETURN, so a stale value
      *> cannot pass).
      *> DERIVATION. RC = "ABCDEFGHIJ". LC=4: record 1 is ABCD;
      *> LC=7: record 2 is ABCDEFG. OPEN I-O, READ: R1 00 04 ABCD.
      *> "WXYZ" over RC(1:4), LC=4 (the same size as the record
      *> replaced), REWRITE: RW 00 04. READ: R2 00 07 ABCDEFG.
      *> LC=6, REWRITE: the size comes from LC (GR10 a) and differs
      *> from the 7 of the record replaced, a boundary violation on
      *> a sequential file (§1985:VII.1.3.5, status 44): RX 44 06,
      *> and record 2 is not replaced. A REWRITE that ignored LC
      *> and used the replaced record's length would print RX 00.
      *> Reopened INPUT: R3 00 04 WXYZ, R4 00 07 ABCDEFG, then the
      *> AT END condition, status 10. A WRITE that ignored LC
      *> (writing all 10 positions) reads back 10.
      *> RELEASE leg (§1985:XI.3.2.4 GR2: the Sort-Merge RECORD
      *> clause is the Sequential I-O one). SD SF varies from 1 to
      *> 10 DEPENDING ON LS; key SK is its first position. Released
      *> "XYZDEFGHIJ" with LS=6, then "ABCDEFGHIJ" with LS=3; in
      *> ascending key order RETURN gives S1 03 ABC, S2 06 XYZDEF,
      *> then AT END. A RELEASE that ignored LS returns 10 for both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1803.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FC ASSIGN TO "g85f1803.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT SF ASSIGN TO "g85f1803s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  FC
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON LC.
       01  RC PIC X(10).
       SD  SF
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON LS.
       01  SR.
           02  SK PIC X.
           02  SREST PIC X(9).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LC PIC 99.
       01  LS PIC 99.
       01  LC-E PIC Z9.
       01  LS-E PIC Z9.
       PROCEDURE DIVISION.
       P0 SECTION.
       P0-A.
           OPEN OUTPUT FC.
           MOVE "ABCDEFGHIJ" TO RC.
           MOVE 4 TO LC.
           WRITE RC.
           MOVE LC TO LC-E
           DISPLAY "W1 " FS " " LC-E.
           MOVE 7 TO LC.
           WRITE RC.
           MOVE LC TO LC-E
           DISPLAY "W2 " FS " " LC-E.
           CLOSE FC.
           OPEN I-O FC.
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R1 END".
           MOVE LC TO LC-E
           DISPLAY "R1 " FS " " LC-E " " RC (1:LC).
           MOVE "WXYZ" TO RC (1:4).
           MOVE 4 TO LC.
           REWRITE RC.
           MOVE LC TO LC-E
           DISPLAY "RW " FS " " LC-E.
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R2 END".
           MOVE LC TO LC-E
           DISPLAY "R2 " FS " " LC-E " " RC (1:LC).
           MOVE 6 TO LC.
           REWRITE RC.
           MOVE LC TO LC-E
           DISPLAY "RX " FS " " LC-E.
           CLOSE FC.
           OPEN INPUT FC.
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R3 END".
           MOVE LC TO LC-E
           DISPLAY "R3 " FS " " LC-E " " RC (1:LC).
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R4 END".
           MOVE LC TO LC-E
           DISPLAY "R4 " FS " " LC-E " " RC (1:LC).
           READ FC AT END
           DISPLAY "END " FS.
           CLOSE FC.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS S-IN
               OUTPUT PROCEDURE IS S-OUT.
           EXIT PROGRAM.
       S-IN SECTION.
       S-IN-A.
           MOVE "XYZDEFGHIJ" TO SR.
           MOVE 6 TO LS.
           RELEASE SR.
           MOVE "ABCDEFGHIJ" TO SR.
           MOVE 3 TO LS.
           RELEASE SR.
       S-OUT SECTION.
       S-OUT-A.
           MOVE 0 TO LS.
           RETURN SF AT END
           DISPLAY "S1 END"
               NOT AT END
               MOVE LS TO LS-E
               DISPLAY "S1 " LS-E " " SR (1:LS)
           END-RETURN.
           MOVE 0 TO LS.
           RETURN SF AT END
           DISPLAY "S2 END"
               NOT AT END
               MOVE LS TO LS-E
               DISPLAY "S2 " LS-E " " SR (1:LS)
           END-RETURN.
           RETURN SF AT END
           DISPLAY "SORT END".
       END PROGRAM G85F1803.
      *>--- test
      *> id: g85_f18_03-use-85
      *> rules: [1985-GR-VII.3.8.4-8, 1985-GR-VII.3.8.4-9, 1985-GR-VII.3.8.4-11, 1985-GR-VII.4.5.4-10]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.3.8.4 GR8: "the number of character positions in
      *> the record must be placed into the data item referenced by
      *> data-name-1 before any RELEASE, REWRITE, or WRITE statement
      *> is executed"
      *> §1985:VII.4.5.4 GR10: "is not equal to the number of
      *> character positions in the record being replaced"
      *> The length item is set before each WRITE, REWRITE or RELEASE
      *> and is left alone by them and by an unsuccessful READ; a
      *> REWRITE of 6 positions over a record of 4 is refused 44.
      *> Sibling of the withdrawn g85_f18_03 (kb/Work PB6880, PB6883,
      *> PB6888): the critical I-O status is displayed inside a USE
      *> procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1803U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FC ASSIGN TO "g85f1803.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT SF ASSIGN TO "g85f1803s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  FC
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON LC.
       01  RC PIC X(10).
       SD  SF
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON LS.
       01  SR.
           02  SK PIC X.
           02  SREST PIC X(9).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  LC PIC 99.
       01  LS PIC 99.
       01  LC-E PIC Z9.
       01  LS-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FC-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FC.
       FC-ERR-P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       P0 SECTION.
       P0-A.
           OPEN OUTPUT FC.
           MOVE "ABCDEFGHIJ" TO RC.
           MOVE 4 TO LC.
           WRITE RC.
           MOVE LC TO LC-E
           DISPLAY "W1 " FS " " LC-E.
           MOVE 7 TO LC.
           WRITE RC.
           MOVE LC TO LC-E
           DISPLAY "W2 " FS " " LC-E.
           CLOSE FC.
           OPEN I-O FC.
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R1 END".
           MOVE LC TO LC-E
           DISPLAY "R1 " FS " " LC-E " " RC (1:LC).
           MOVE "WXYZ" TO RC (1:4).
           MOVE 4 TO LC.
           REWRITE RC.
           MOVE LC TO LC-E
           DISPLAY "RW " FS " " LC-E.
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R2 END".
           MOVE LC TO LC-E
           DISPLAY "R2 " FS " " LC-E " " RC (1:LC).
           CLOSE FC.
           OPEN INPUT FC.
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R3 END".
           MOVE LC TO LC-E
           DISPLAY "R3 " FS " " LC-E " " RC (1:LC).
           MOVE 0 TO LC.
           READ FC AT END
           DISPLAY "R4 END".
           MOVE LC TO LC-E
           DISPLAY "R4 " FS " " LC-E " " RC (1:LC).
           READ FC AT END
           DISPLAY "END " FS.
           CLOSE FC.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS S-IN
               OUTPUT PROCEDURE IS S-OUT.
           OPEN I-O FC.
           READ FC AT END DISPLAY "UNREACHED END".
           MOVE 6 TO LC.
           REWRITE RC.
           DISPLAY "UNREACHED".
           STOP RUN.
       S-IN SECTION.
       S-IN-A.
           MOVE "XYZDEFGHIJ" TO SR.
           MOVE 6 TO LS.
           RELEASE SR.
           MOVE "ABCDEFGHIJ" TO SR.
           MOVE 3 TO LS.
           RELEASE SR.
       S-OUT SECTION.
       S-OUT-A.
           MOVE 0 TO LS.
           RETURN SF AT END
           DISPLAY "S1 END"
               NOT AT END
               MOVE LS TO LS-E
               DISPLAY "S1 " LS-E " " SR (1:LS)
           END-RETURN.
           MOVE 0 TO LS.
           RETURN SF AT END
           DISPLAY "S2 END"
               NOT AT END
               MOVE LS TO LS-E
               DISPLAY "S2 " LS-E " " SR (1:LS)
           END-RETURN.
           RETURN SF AT END
           DISPLAY "SORT END".
      *>--- test
      *> id: g85_bf22_07
      *> rules: [1985-SR-VII.3.8.3-1]
      *> accept: [85]
      *>---
      *> §1985:VII.3.8.3 SR1 - Format 1: no record description larger
      *> than integer-1; records of integer-1 or fewer positions are
      *> accepted. RULE (cite.py OK): "No record description entry for
      *> the file may specify a number of character positions greater
      *> than integer-1." FD SF has RECORD CONTAINS 10 CHARACTERS and two
      *> record descriptions, SF-LONG of 10 positions (equal: the
      *> boundary) and SF-SHORT of 6 (fewer). The program must translate
      *> at 85. DERIVATION: §1985:VII.3.8.4 GR3 (cite.py OK) "Integer-1
      *> specifies the number of character positions contained in each
      *> record in the file." SF-LONG ABCDEFGHIJ is written and read
      *> back: L=ABCDEFGHIJ. §1985:VI.5.3.4 GR3 (cite.py OK): the 01
      *> entries under one FD "represent implicit redefinitions of the
      *> same area", so SF-SHORT is its first 6 positions: S=ABCDEF.
      *> The next READ is AT END: EOF.
      *> A leg fails if the smaller or the equal record is refused, or
      *> the record is not 10 positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2207.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "G85BF227.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF
           RECORD CONTAINS 10 CHARACTERS.
       01  SF-LONG PIC X(10).
       01  SF-SHORT.
           02  SF-S1 PIC X(2).
           02  SF-S2 PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT SF.
           MOVE "ABCDEFGHIJ" TO SF-LONG.
           WRITE SF-LONG.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF1".
           DISPLAY "L=" SF-LONG.
           DISPLAY "S=" SF-SHORT.
           READ SF AT END DISPLAY "EOF".
           CLOSE SF.
           EXIT PROGRAM.
       END PROGRAM G85BF2207.
      *>--- test
      *> id: 1985-SR-VII_3_8_3-4
      *> rules: [1985-SR-VII.3.8.3-4]
      *> portable: unverified
      *>---
      *> §1985:VII.3.8.3 SR4 (THE RECORD CLAUSE). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2922 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
               DEPENDING ON WS-LEN.
       01  F1-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC S9(4).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5361-record-depending-sum-counter-85
      *> rules: [1985-SR-VII.3.8.3-4]
      *>---
      *> kb/Work PB5361. §1985:VII.3.8.3 SR4 (cite.py: OK): "Data-name-1
      *> must describe an elementary unsigned integer in the
      *> Working-Storage or Linkage Section." At COBOL-85 a sum counter
      *> is a data-name wherever it is written (§1985:XIII.3.9.3 SR10d),
      *> so RECORD VARYING ... DEPENDING ON KTOT names the counter, a
      *> signed item of the report section: SR4 is the rule it breaks.
      *> The refusal must name that 1985 rule, never the 2023 section
      *> rule (§2023:13.8.6.2.3) COBOL-85 does not have. A refusal at
      *> 85: a compiler that accepts it fails, and one that cites a 2023
      *> clause fails the expect text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5361B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "pb5361b.txt".
           SELECT PFILE ASSIGN TO "pb5361bp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       FD  PFILE RECORD VARYING FROM 1 TO 10 DEPENDING ON KTOT.
       01  PREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-V PIC 9 VALUE 2.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE W-V.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  KTOT COLUMN 1 PIC 9(3) SUM W-V.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb5801_record_depending_level66_85
      *> rules: [1985-SR-VII.3.8.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5801. §1985:VII.3.8.3 SR4: "Data-name-1 must describe
      *>   an elementary unsigned integer in the Working-Storage or
      *>   Linkage Section". LN66 RENAMES the PIC 99 item G-LN, whose
      *>   attributes it has (§1985:VI.5.11.4 GR2), so it is legal.
      *> DERIVATION. §1985:VII.3.8.4 GR8: "the number of character
      *>   positions in the record must be placed into the data item
      *>   referenced by data-name-1" before the WRITE, so the records
      *>   written are ABC (3) and VWXYZ (5). §1985:VII.3.8.4 GR11: after
      *>   a READ "the contents of the data item referenced by data-name-1
      *>   will indicate the number of character positions in the record
      *>   just read": G-LN is set to 03, then 05.
      *> Fails if the compiler ends with an exception (it did, kb/Work
      *>   PB5801), or a record length is taken from or stored into
      *>   anywhere but G-LN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO P5801RD.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON LN66.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  G1.
           02  G-LN PIC 99.
       66  LN66 RENAMES G-LN.
       01  G-LN-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ABCDEFGHIJ" TO R1.
           MOVE 3 TO LN66.
           WRITE R1.
           MOVE "VWXYZ" TO R1.
           MOVE 5 TO G-LN.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE 0 TO G-LN.
           READ F1 AT END DISPLAY "EOF".
           MOVE G-LN TO G-LN-E
           DISPLAY "LEN " G-LN-E " " R1 (1:LN66).
           MOVE 0 TO G-LN.
           READ F1 AT END DISPLAY "EOF".
           MOVE G-LN TO G-LN-E
           DISPLAY "LEN " G-LN-E " " R1 (1:LN66).
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PB5801RD.
