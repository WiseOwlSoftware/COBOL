      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-III_2-p128
      *> rules: [1985-GR-III.2-p128]
      *> accept: [85]
      *>---
      *> §1985:III.2 p128 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-02.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXP.
      * III.2 p128: the content of an index identifies a particular
      * element of a table.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E           PIC X OCCURS 4 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO T.
           SET IX TO 2.
           DISPLAY "E2=" E (IX).
           SET IX UP BY 1.
           DISPLAY "E3=" E (IX).
           EXIT PROGRAM.
       END PROGRAM IDXP.
      *>--- test
      *> id: 1985-GR-III_2-p136
      *> rules: [1985-GR-III.2-p136]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:III.2 p136 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p136: input mode lasts from OPEN INPUT until a
      * CLOSE without REEL/UNIT. READ succeeds in input mode, and
      * after CLOSE the file is not in input mode (READ status 47).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P136.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p136.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R. WRITE R.
           MOVE "BBBB" TO R. WRITE R.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF1".
           DISPLAY "READ1 " FS " " R.
           CLOSE F REEL.
           DISPLAY "CLOSE-REEL " FS.
           READ F AT END DISPLAY "EOF2".
           DISPLAY "READ2 " FS " " R.
           CLOSE F.
           READ F AT END DISPLAY "EOF3".
           DISPLAY "READ3 " FS.
           IF FS = "47"
               DISPLAY "P136 OK"
           ELSE
               DISPLAY "P136 FAIL".
           EXIT PROGRAM.
       END PROGRAM P136.
      *>--- test
      *> id: 1985-GR-III_2-p136-use-85
      *> rules: [1985-GR-III.2-p136]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR3: "The file remains in the open mode"
      *> The open mode lasts until a CLOSE without REEL or UNIT: after
      *> CLOSE REEL the file is still in the input mode, so a CLOSE
      *> without the phrase succeeds (00, not the 42 of a file not in
      *> an open mode); after that CLOSE the READ ends 47. The CLOSE
      *> REEL shows only its status class, 0: it is 07 on a
      *> non-reel/unit medium and 00 on a reel/unit one (§1985:VII.1.3.5,
      *> "the referenced file is on a non-reel/unit medium"), and which
      *> medium the ASSIGN literal names is the implementor's
      *> (§1985:VII.2.3.4 GR3). No READ follows the CLOSE REEL: on a
      *> reel/unit medium "the file position indicator is set to
      *> indicate that no next reel/unit exists" (§1985:VII.4.2.4 GR3,
      *> F), on a non-reel/unit one it is unchanged, so what that READ
      *> returns depends on the medium.
      *> Sibling of the withdrawn 1985-GR-III_2-p136 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P136U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p136u.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1P.
           DISPLAY "USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-P SECTION.
       MAIN-P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R. WRITE R.
           MOVE "BBBB" TO R. WRITE R.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF1".
           DISPLAY "READ1 " FS " " R.
           CLOSE F REEL.
           DISPLAY "CLOSE-REEL " FS(1:1).
           CLOSE F.
           DISPLAY "CLOSE " FS.
           READ F AT END DISPLAY "EOF3".
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM P136U.
      *>--- test
      *> id: 1985-GR-III_2-p141
      *> rules: [1985-GR-III.2-p141]
      *> portable: unverified
      *>---
      *> §1985:III.2 p141 ((section preamble)). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p141 / p142: where a general format says integer,
      * the literal must be an integer; 3.0 has a digit position to
      * the right of the decimal point, so OCCURS 3.0 is refused.
      * Control: p141_integer_literal_control.cob (OCCURS 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P141R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 3.0 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P141R ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-III_2-p143
      *> rules: [1985-GR-III.2-p143]
      *> accept: [85]
      *>---
      *> §1985:III.2 p143 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p143 (Amendment 1): an integer function returns a
      * numeric value with all digits right of the decimal point
      * zero, and is usable where an integer argument is required.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P143.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9V99.
       01  W PIC X(5) VALUE "HELLO".
       01  C PIC X.
       01  X-E PIC Z9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE X = FUNCTION INTEGER (2.75).
           MOVE X TO X-E
           DISPLAY "INTEGER " X-E.
           COMPUTE X = FUNCTION LENGTH (W).
           MOVE X TO X-E
           DISPLAY "LENGTH " X-E.
           MOVE FUNCTION CHAR (FUNCTION ORD ("A")) TO C.
           DISPLAY "CHAR-ORD " C.
           IF FUNCTION INTEGER (2.75) = 2 AND
              FUNCTION LENGTH (W) = 5 AND C = "A"
               DISPLAY "P143 OK"
           ELSE
               DISPLAY "P143 FAIL".
           EXIT PROGRAM.
       END PROGRAM P143.
      *>--- test
      *> id: 1985-GR-III_2-p148
      *> rules: [1985-GR-III.2-p148]
      *> accept: [85]
      *>---
      *> §1985:III.2 p148 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p148: the invalid key condition arises when a
      * key value of an indexed or relative file is invalid: a READ
      * of a record that does not exist takes INVALID KEY on both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P148.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "p148.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-K
               FILE STATUS IS FS1.
           SELECT RL ASSIGN TO "p148.rel"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-R.
           05  IX-K PIC X(3).
           05  IX-D PIC X(3).
       FD  RL.
       01  RL-R PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       01  RK PIC 99.
       01  HITS PIC 9 VALUE 0.
       01  HITS-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IX.
           MOVE "K01" TO IX-K. MOVE "AAA" TO IX-D.
           WRITE IX-R INVALID KEY DISPLAY "W1 INVALID".
           CLOSE IX.
           OPEN INPUT IX.
           MOVE "K99" TO IX-K.
           READ IX INVALID KEY ADD 1 TO HITS
               DISPLAY "IX INVALID KEY " FS1.
           CLOSE IX.
           OPEN OUTPUT RL.
           MOVE 1 TO RK. MOVE "BBB" TO RL-R.
           WRITE RL-R INVALID KEY DISPLAY "W2 INVALID".
           CLOSE RL.
           OPEN INPUT RL.
           MOVE 7 TO RK.
           READ RL INVALID KEY ADD 1 TO HITS
               DISPLAY "RL INVALID KEY " FS2.
           CLOSE RL.
           IF HITS = 2
               DISPLAY "P148 OK"
           ELSE
               MOVE HITS TO HITS-E
               DISPLAY "P148 FAIL " HITS-E.
           EXIT PROGRAM.
       END PROGRAM P148.
      *>--- test
      *> id: 1985-GR-III_2-p151
      *> rules: [1985-GR-III.2-p151]
      *> portable: unverified
      *>---
      *> §1985:III.2 p151 ((section preamble)). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p151: a key word is required when its format is
      * used. MOVE without its key word TO is refused.
      * Control: p151_key_word_control.cob (MOVE A TO B).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P151R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       01  B PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE A B.
           DISPLAY "P151R ACCEPTED " B.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-III_2-p153
      *> rules: [1985-GR-III.2-p153]
      *> accept: [85]
      *>---
      *> §1985:III.2 p153 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p153: a letter is one of A-Z or a-z. The class
      * tests ALPHABETIC, ALPHABETIC-UPPER and ALPHABETIC-LOWER
      * accept every letter of each set and refuse a digit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P153.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  UPS PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01  LO PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01  MX PIC X(4) VALUE "aB1c".
       01  OKS PIC 9 VALUE 0.
       01  OKS-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF UPS ALPHABETIC-UPPER ADD 1 TO OKS.
           IF LO ALPHABETIC-LOWER ADD 1 TO OKS.
           IF UPS ALPHABETIC AND LO ALPHABETIC ADD 1 TO OKS.
           IF MX NOT ALPHABETIC ADD 1 TO OKS.
           IF LO NOT ALPHABETIC-UPPER ADD 1 TO OKS.
           IF OKS = 5
               DISPLAY "P153 OK"
           ELSE
               MOVE OKS TO OKS-E
               DISPLAY "P153 FAIL " OKS-E.
           EXIT PROGRAM.
       END PROGRAM P153.
      *>--- test
      *> id: 1985-GR-III_2-p159
      *> rules: [1985-GR-III.2-p159, 1985-GR-III.2-p160]
      *> accept: [85]
      *>---
      *> §1985:III.2 p159; §1985:III.2 p160 ((section preamble)). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * Refuter probe for 1985-GR-III.2-p159 / p160: report lines
      * are numbered from 1 at the top of EACH page (a paged report,
      * two pages). Every physical line is shown with its number on
      * its page; a form feed starts a new page.
      * Expect: P1 L01 PH, P1 L03-L05 D, P2 L01 PH, P2 L03-L04 D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P159TP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P159TP.TXT".
           SELECT CHK ASSIGN TO "P159TP.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-PG   PIC 9     VALUE 1.
       01  WS-N    PIC 9     VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-PG-E PIC X.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 6 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 5.
       01  PH1 TYPE PH LINE 1.
           03  COLUMN 1 PIC X(2) VALUE "PH".
           03  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(1) VALUE "D".
           03  COLUMN 3 PIC 9 SOURCE WS-N.
           03  COLUMN 5 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           PERFORM 5 TIMES
               ADD 1 TO WS-N
               GENERATE D1
           END-PERFORM.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF WS-BYTE = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
           IF WS-BYTE = SYM-X0C
               IF WS-I > 0
                   PERFORM SHOW-LINE
               END-IF
               DISPLAY "FF"
               MOVE 0 TO WS-LN
               ADD 1 TO WS-PG
           ELSE
           IF WS-BYTE NOT = SYM-X0D
               ADD 1 TO WS-I
               MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-IF
           END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           MOVE WS-PG TO WS-PG-E
           MOVE WS-LN TO WS-LN-E
           DISPLAY "P" WS-PG-E " L" WS-LN-E " [" WS-LINE(1:8) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM P159TP.
      *>--- test
      *> id: 1985-GR-III_2-p163
      *> rules: [1985-GR-III.2-p163]
      *> accept: [85]
      *>---
      *> §1985:III.2 p163 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p163: AND and OR connect conditions, NOT negates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P163.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       01  OKS PIC 9 VALUE 0.
       01  OKS-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = 1 AND B = 2 ADD 1 TO OKS.
           IF A = 9 OR B = 2 ADD 1 TO OKS.
           IF NOT A = 9 ADD 1 TO OKS.
           IF A = 1 AND B = 9 OR A = 1 ADD 1 TO OKS.
           IF NOT (A = 1 AND B = 2)
               CONTINUE
           ELSE
               ADD 1 TO OKS.
           IF A = 9 AND B = 2 OR A = 9
               MOVE 0 TO OKS.
           IF OKS = 5
               DISPLAY "P163 OK"
           ELSE
               MOVE OKS TO OKS-E
               DISPLAY "P163 FAIL " OKS-E.
           EXIT PROGRAM.
       END PROGRAM P163.
      *>--- test
      *> id: 1985-GR-III_2-p167
      *> rules: [1985-GR-III.2-p167, 1985-GR-III.2-p168]
      *> accept: [85]
      *>---
      *> §1985:III.2 p167; §1985:III.2 p168 ((section preamble)). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MASS.
      * 1985 III.2 p167 mass storage: data organized and maintained
      * both sequentially and nonsequentially; p168 the MSCS directs
      * the processing of mass storage files (REWRITE replaces,
      * DELETE removes, random READ selects by key).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "mass.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 ST PIC XX.
       01 SEQ PIC X(12) VALUE SPACES.
       01 FAILS PIC 99 VALUE 0.
       01  FAILS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RELF.
      * written out of order: nonsequential maintenance
           MOVE 3 TO RK. MOVE "CCCC" TO RREC.
           WRITE RREC INVALID KEY ADD 1 TO FAILS.
           MOVE 1 TO RK. MOVE "AAAA" TO RREC.
           WRITE RREC INVALID KEY ADD 1 TO FAILS.
           MOVE 2 TO RK. MOVE "BBBB" TO RREC.
           WRITE RREC INVALID KEY ADD 1 TO FAILS.
           IF ST NOT = "00" ADD 1 TO FAILS.
           CLOSE RELF.
           OPEN I-O RELF.
      * random read selects record 2 by its key
           MOVE 2 TO RK.
           READ RELF INVALID KEY ADD 1 TO FAILS.
           DISPLAY "RANDOM 2 [" RREC "] " ST.
           IF RREC NOT = "BBBB" ADD 1 TO FAILS.
      * the MSCS replaces record 1 and removes record 3
           MOVE 1 TO RK.
           READ RELF INVALID KEY ADD 1 TO FAILS.
           MOVE "XXXX" TO RREC.
           REWRITE RREC INVALID KEY ADD 1 TO FAILS.
           DISPLAY "REWRITE 1 " ST.
           MOVE 3 TO RK.
           DELETE RELF RECORD INVALID KEY ADD 1 TO FAILS.
           DISPLAY "DELETE 3 " ST.
           READ RELF INVALID KEY DISPLAY "READ 3 INVALID " ST.
           IF ST NOT = "23" ADD 1 TO FAILS.
      * sequential processing of the same file, in key order
           MOVE 1 TO RK.
           START RELF KEY IS NOT LESS THAN RK
               INVALID KEY ADD 1 TO FAILS.
           READ RELF NEXT RECORD AT END ADD 1 TO FAILS.
           MOVE RREC TO SEQ (1:4).
           READ RELF NEXT RECORD AT END ADD 1 TO FAILS.
           MOVE RREC TO SEQ (5:4).
           READ RELF NEXT RECORD AT END MOVE "EOF " TO SEQ (9:4).
           DISPLAY "SEQUENTIAL [" SEQ "]".
           IF SEQ NOT = "XXXXBBBBEOF " ADD 1 TO FAILS.
           CLOSE RELF.
           IF FAILS = 0
               DISPLAY "MASS PASS"
           ELSE
               MOVE FAILS TO FAILS-E
               DISPLAY "MASS FAIL " FAILS-E.
           EXIT PROGRAM.
       END PROGRAM MASS.
      *>--- test
      *> id: 1985-GR-III_2-p17
      *> rules: [1985-GR-III.2-p17]
      *> accept: [85]
      *>---
      *> §1985:III.2 p17 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKFILE.
      * 1985 III.2 p17: block size has no direct relationship to the
      * size of the file. 3 records, BLOCK CONTAINS 5 RECORDS: the
      * file read back holds exactly 3 records, not a block of 5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "BLKFILE.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 BLOCK CONTAINS 5 RECORDS.
       01  F1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-N   PIC 9 VALUE 0.
       01  WS-EOF PIC X VALUE "N".
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "AAAA" TO F1-REC. WRITE F1-REC.
           MOVE "BBBB" TO F1-REC. WRITE F1-REC.
           MOVE "CCCC" TO F1-REC. WRITE F1-REC.
           CLOSE F1.
           OPEN INPUT F1.
           PERFORM UNTIL WS-EOF = "Y"
               READ F1 AT END MOVE "Y" TO WS-EOF
                   NOT AT END ADD 1 TO WS-N
               END-READ
           END-PERFORM.
           CLOSE F1.
           IF WS-N = 3
               DISPLAY "BLKFILE OK 3"
           ELSE
               MOVE WS-N TO WS-N-E
               DISPLAY "BLKFILE FAIL " WS-N-E
           END-IF.
           EXIT PROGRAM.
       END PROGRAM BLKFILE.
