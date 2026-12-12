      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-III_2-p245
      *> rules: [1985-GR-III.2-p245, 1985-GR-III.2-p320, 1985-GR-III.2-p327]
      *> accept: [85]
      *>---
      *> §1985:III.2 p245; §1985:III.2 p320; §1985:III.2 p327 ((section
      *> preamble)). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/g-99.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REELPRB.
      * 1985 III.2 p245/p320/p327: reel, unit and volume are one term,
      * a portion of a medium whose dimensions the implementor fixes.
      * CLOSE REEL and CLOSE UNIT alike complete successfully on an
      * output file and the writes that follow them succeed: on a
      * reel/unit medium a reel swap occurs and the file stays open, on
      * a non-reel/unit medium nothing else happens (VII.4.2.4 GR3 F).
      * kb/Work PB6897: the status shows only its class, 0 (07 on a
      * non-reel/unit medium, 00 on a reel/unit one, VII.1.3.5; which
      * the ASSIGN literal names is the implementor's, VII.2.3.4 GR3),
      * and no READ follows a CLOSE REEL or UNIT of the input file: on a
      * reel/unit medium "the file position indicator is set to indicate
      * that no next reel/unit exists" (VII.4.2.4 GR3 F), so what the
      * READ returns is the medium's.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "reel.dat"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 SREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 STS PIC X(8) VALUE SPACES.
       01 SEQ PIC X(12) VALUE SPACES.
       01 FAILS PIC 99 VALUE 0.
       01  FAILS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SF.
           MOVE "AAAA" TO SREC. WRITE SREC.
           CLOSE SF REEL.
           MOVE ST (1:1) TO STS (1:1).
           MOVE "BBBB" TO SREC. WRITE SREC.
           MOVE ST TO STS (2:2).
           CLOSE SF UNIT.
           MOVE ST (1:1) TO STS (4:1).
           MOVE "CCCC" TO SREC. WRITE SREC.
           MOVE ST TO STS (5:2).
           CLOSE SF.
           MOVE ST TO STS (7:2).
           OPEN INPUT SF.
           READ SF AT END ADD 1 TO FAILS.
           MOVE SREC TO SEQ (1:4).
           READ SF AT END ADD 1 TO FAILS.
           MOVE SREC TO SEQ (5:4).
           READ SF AT END ADD 1 TO FAILS.
           MOVE SREC TO SEQ (9:4).
           CLOSE SF.
           DISPLAY "STATUS [" STS "] DATA [" SEQ "]".
           IF STS NOT = "00000000" ADD 1 TO FAILS.
           IF SEQ NOT = "AAAABBBBCCCC" ADD 1 TO FAILS.
           IF FAILS = 0
               DISPLAY "REEL PASS"
           ELSE
               MOVE FAILS TO FAILS-E
               DISPLAY "REEL FAIL " FAILS-E.
           EXIT PROGRAM.
       END PROGRAM REELPRB.
      *>--- test
      *> id: 1985-GR-III_2-p253
      *> rules: [1985-GR-III.2-p253, 1985-GR-III.2-p255, 1985-GR-III.2-p283]
      *> accept: [85]
      *>---
      *> §1985:III.2 p253; §1985:III.2 p255; §1985:III.2 p283 ((section
      *> preamble)). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/g-05.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILES85.
      * 1985 III.2 Relative Key / Relative Record Number /
      * Sequential Access: records written sequentially get ordinal
      * numbers 1,2,3; relative key 2 then names the 2nd record.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELW ASSIGN TO "G05REL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WK.
           SELECT RELR ASSIGN TO "G05REL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
           SELECT SF ASSIGN TO "G05SEQ.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RELW.
       01  WREC       PIC X(5).
       FD  RELR.
       01  RREC       PIC X(5).
       FD  SF.
       01  SREC       PIC X(5).
       WORKING-STORAGE SECTION.
       01  WK         PIC 9(4) VALUE 0.
       01  RK         PIC 9(4) VALUE 0.
       01  WK-E PIC ZZZ9.
       01  RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RELW.
           MOVE "AAAAA" TO WREC.
           WRITE WREC INVALID KEY DISPLAY "W-INV".
           MOVE WK TO WK-E
           DISPLAY "WK=" WK-E.
           MOVE "BBBBB" TO WREC.
           WRITE WREC INVALID KEY DISPLAY "W-INV".
           MOVE WK TO WK-E
           DISPLAY "WK=" WK-E.
           MOVE "CCCCC" TO WREC.
           WRITE WREC INVALID KEY DISPLAY "W-INV".
           MOVE WK TO WK-E
           DISPLAY "WK=" WK-E.
           CLOSE RELW.
           OPEN INPUT RELR.
           MOVE 2 TO RK.
           READ RELR INVALID KEY DISPLAY "REL-INVALID".
           DISPLAY "REL2=" RREC.
           MOVE 3 TO RK.
           READ RELR INVALID KEY DISPLAY "REL-INVALID".
           DISPLAY "REL3=" RREC.
           MOVE 1 TO RK.
           START RELR KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "S-INV".
           READ RELR NEXT AT END DISPLAY "REL-END".
           MOVE RK TO RK-E
           DISPLAY "NEXT=" RREC " KEY=" RK-E.
           READ RELR NEXT AT END DISPLAY "REL-END".
           MOVE RK TO RK-E
           DISPLAY "NEXT=" RREC " KEY=" RK-E.
           CLOSE RELR.
           OPEN OUTPUT SF.
           MOVE "11111" TO SREC. WRITE SREC.
           MOVE "22222" TO SREC. WRITE SREC.
           MOVE "33333" TO SREC. WRITE SREC.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "SEQ-END".
           DISPLAY "SEQ=" SREC.
           READ SF AT END DISPLAY "SEQ-END".
           DISPLAY "SEQ=" SREC.
           READ SF AT END DISPLAY "SEQ-END".
           DISPLAY "SEQ=" SREC.
           READ SF AT END DISPLAY "SEQ-END".
           CLOSE SF.
           EXIT PROGRAM.
       END PROGRAM FILES85.
      *>--- test
      *> id: 1985-GR-III_2-p258
      *> rules: [1985-GR-III.2-p258, 1985-GR-III.2-p263, 1985-GR-III.2-p266, 1985-GR-III.2-p267]
      *> accept: [85]
      *>---
      *> §1985:III.2 p258; §1985:III.2 p263; §1985:III.2 p266;
      *> §1985:III.2 p267 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RW85.
      * 1985 III.2 Report File / Report Line / RWCS: an output file
      * whose FD has a REPORT clause; lines numbered from 1 at the top.
      * Expect G05RW.TXT = "HEAD1", "", "  DET03"; LC=03 after GENERATE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "G05RW.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  LC         PIC 99.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 3.
       01  TYPE IS REPORT HEADING.
           05  LINE 1 COLUMN 1 PIC X(5) VALUE "HEAD1".
       01  DL TYPE IS DETAIL.
           05  LINE 3 COLUMN 3 PIC X(5) VALUE "DET03".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRTF.
           INITIATE RPT.
           GENERATE DL.
           MOVE LINE-COUNTER OF RPT TO LC.
           MOVE LC TO LC-E
           DISPLAY "LC=" LC-E.
           TERMINATE RPT.
           CLOSE PRTF.
           EXIT PROGRAM.
       END PROGRAM RW85.
      *>--- test
      *> id: 1985-GR-III_2-p269
      *> rules: [1985-GR-III.2-p269]
      *> accept: [85]
      *>---
      *> §1985:III.2 p269 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESRC.
      * 1985 III.2 p269 resource: a facility controlled by the operating
      * system that an executing program can use. X.5.2.4 GR3: the
      * object time resources checked for a called program's
      * availability are the implementor's; an unavailable one takes
      * ON EXCEPTION, an available one runs.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FAILS PIC 99 VALUE 0.
       01 HIT PIC X VALUE "N".
       01  FAILS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           CALL "NOSUCHPG"
               ON EXCEPTION MOVE "Y" TO HIT.
           DISPLAY "UNAVAILABLE TAKEN " HIT.
           IF HIT NOT = "Y" ADD 1 TO FAILS.
           MOVE "N" TO HIT.
           CALL "RESSUB"
               ON EXCEPTION MOVE "Y" TO HIT.
           DISPLAY "AVAILABLE TAKEN " HIT.
           IF HIT NOT = "N" ADD 1 TO FAILS.
           IF FAILS = 0
               DISPLAY "RESRC PASS"
           ELSE
               MOVE FAILS TO FAILS-E
               DISPLAY "RESRC FAIL " FAILS-E.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESSUB.
       PROCEDURE DIVISION.
       S1.
           DISPLAY "RESSUB RUNS".
           EXIT PROGRAM.
       END PROGRAM RESSUB.
       END PROGRAM RESRC.
      *>--- test
      *> id: 1985-GR-III_2-p272
      *> rules: [1985-GR-III.2-p272, 1985-GR-III.2-p281]
      *> accept: [85]
      *>---
      *> §1985:III.2 p272; §1985:III.2 p281 ((section preamble)). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER85.
      * 1985 III.2 Run Unit / Separately Compiled Program: one
      * separately compiled program and its contained program run as
      * one run unit and interact through a CALL parameter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V          PIC 9(4) VALUE 10.
       01  V-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           CALL "INNER85" USING V.
           MOVE V TO V-E
           DISPLAY "V=" V-E.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER85.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L          PIC 9(4).
       PROCEDURE DIVISION USING L.
       Q1.
           ADD 5 TO L.
           EXIT PROGRAM.
       END PROGRAM INNER85.
       END PROGRAM OUTER85.
      *>--- test
      *> id: 1985-GR-III_2-p274
      *> rules: [1985-GR-III.2-p274]
      *> accept: [85]
      *>---
      *> §1985:III.2 p274 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-05.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECT85.
      * 1985 III.2 Section / Section Header / Segment-Number: sections
      * of zero, one and two paragraphs; both Environment Division
      * section headers; one- and two-digit segment-numbers.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G05SECT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR         PIC X.
       WORKING-STORAGE SECTION.
       01  C          PIC 9 VALUE 0.
       01  C-E PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           PERFORM S-ZERO.
           PERFORM S-ONE.
           PERFORM S-TWO.
           PERFORM S-SEG.
           MOVE C TO C-E
           DISPLAY "C=" C-E.
           EXIT PROGRAM.
       S-ZERO SECTION.
       S-ONE SECTION 5.
       O1.
           ADD 1 TO C.
       S-TWO SECTION 7.
       T1.
           ADD 1 TO C.
       T2.
           ADD 1 TO C.
       S-SEG SECTION 50.
       G1.
           ADD 1 TO C.
       END PROGRAM SECT85.
      *>--- test
      *> id: 1985-GR-III_2-p3
      *> rules: [1985-GR-III.2-p3]
      *> accept: [85]
      *>---
      *> §1985:III.2 p3 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p3: an actual decimal point is the period in an
      * edited item. Expect: POINT 12.34 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3PT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E   PIC 99.99.
       PROCEDURE DIVISION.
       P0.
           MOVE 12.34 TO E.
           IF E = "12.34"
               DISPLAY "POINT " E " OK"
           ELSE
               DISPLAY "POINT " E " BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM P3PT.
      *>--- test
      *> id: 1985-GR-III_2-p312
      *> rules: [1985-GR-III.2-p312]
      *> accept: [85]
      *>---
      *> §1985:III.2 p312 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TABCONSEC.
      * 1985 III.2 Table: "a set of logically consecutive items of
      * data ... defined ... by means of the OCCURS clause": the
      * elements of W-T follow one another in order, so the group
      * W-T holds E(1) E(2) E(3) and E(n) is the n-th position.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-T.
           05  W-E      PIC XX OCCURS 3 TIMES.
       01  W-OK         PIC 9 VALUE 0.
       01  W-OK-E PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "AABBCC" TO W-T.
           IF W-E (1) = "AA" ADD 1 TO W-OK.
           IF W-E (2) = "BB" ADD 1 TO W-OK.
           IF W-E (3) = "CC" ADD 1 TO W-OK.
           MOVE "XY" TO W-E (2).
           IF W-T = "AAXYCC" ADD 1 TO W-OK.
           IF W-OK = 4
           DISPLAY "TABCONSEC PASS"
               ELSE
               MOVE W-OK TO W-OK-E
               DISPLAY "TABCONSEC FAIL " W-OK-E.
           EXIT PROGRAM.
       END PROGRAM TABCONSEC.
      *>--- test
      *> id: 1985-GR-III_2-p32
      *> rules: [1985-GR-III.2-p32]
      *> accept: [85]
      *>---
      *> §1985:III.2 p32 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p32: print-line columns are numbered from 1 at
      * the leftmost position: COLUMN 1 and COLUMN 5 land at the
      * first and fifth characters. Expect: COL [A   B] OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P32CL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P32CL.TXT".
           SELECT CHK ASSIGN TO "P32CL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-DONE PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
           05  COLUMN 5 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DL.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y" OR WS-DONE = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-LINE = "A   B"
               DISPLAY "COL [" WS-LINE (1:5) "] OK"
           ELSE
               DISPLAY "COL [" WS-LINE "] BAD"
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               IF WS-I > 0
                   MOVE "Y" TO WS-DONE
               END-IF
           ELSE
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       END PROGRAM P32CL.
      *>--- test
      *> id: 1985-GR-III_2-p321
      *> rules: [1985-GR-III.2-p321]
      *> accept: [85]
      *>---
      *> §1985:III.2 p321 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSUCC.
      * 1985 III.2 Unsuccessful Execution: a WRITE that fails with a
      * duplicate key leaves the data it references unaffected and
      * sets the I-O status.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "UNSUCC.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS W-KEY
               FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  R-REC        PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-KEY        PIC 9(4).
       01  W-FS         PIC XX.
       01  W-OK         PIC 9 VALUE 0.
       01  W-KEY-E PIC ZZZ9.
       01  W-OK-E PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RELF.
           MOVE 3 TO W-KEY.
           MOVE "AAAA" TO R-REC.
           WRITE R-REC INVALID KEY
           DISPLAY "FIRST WRITE FAILED".
           MOVE "BBBB" TO R-REC.
           WRITE R-REC INVALID KEY ADD 1 TO W-OK.
           MOVE W-KEY TO W-KEY-E
           DISPLAY "FS=" W-FS " REC=" R-REC " KEY=" W-KEY-E.
           IF W-FS = "22" ADD 1 TO W-OK.
           IF R-REC = "BBBB" ADD 1 TO W-OK.
           IF W-KEY = 3 ADD 1 TO W-OK.
           CLOSE RELF.
           IF W-OK = 4
           DISPLAY "UNSUCC PASS"
               ELSE
               MOVE W-OK TO W-OK-E
               DISPLAY "UNSUCC FAIL " W-OK-E.
           EXIT PROGRAM.
       END PROGRAM UNSUCC.
      *>--- test
      *> id: 1985-GR-III_2-p323
      *> rules: [1985-GR-III.2-p323]
      *> portable: unverified
      *>---
      *> §1985:III.2 p323 ((section preamble)). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARGRP.
      * 1985 III.2 Variable: a group item is not a numeric elementary
      * item, so it shall not be a variable of an arithmetic
      * expression (the one line changed from varctl.cob).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-GRP.
           05  W-V      PIC 99 VALUE 20.
       01  W-R          PIC 999.
       PROCEDURE DIVISION.
       P1.
           COMPUTE W-R = W-GRP + 1.
           IF W-R = 21 DISPLAY "VARCTL PASS"
               ELSE DISPLAY "VARCTL FAIL " W-R.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-III_2-p331
      *> rules: [1985-GR-III.2-p331]
      *> accept: [85]
      *>---
      *> §1985:III.2 NOTE 2 (after the COBOL character set table):
      *> "When the computer character set includes lowercase letters,
      *> they may be used in character-strings and text words. Except
      *> when used in nonnumeric literals and some PICTURE symbols,
      *> each lowercase letter is equivalent to the corresponding
      *> uppercase letter." The program writes its words and a data-name
      *> in lowercase and refers to the data-name in uppercase (the same
      *> name), and writes a lowercase PICTURE symbol x; the letters of
      *> a nonnumeric literal stay distinct, so "abc" is not equal to
      *> "ABC" (kb/Work PB6745, refuter 85z-01).
       identification division.
       program-id. lowernote.
       data division.
       working-storage section.
       01  word-one   pic x(3) value "abc".
       01  word-two   pic x(3) value "ABC".
       01  Mixed-Name pic x    value "7".
       procedure division.
       main-para.
           if WORD-ONE = word-two
               display "LITERAL LETTERS EQUAL"
           else
               display "LITERAL LETTERS DISTINCT"
           end-if.
           display "NAME " MIXED-NAME " " mixed-name.
           move "q" to word-one.
           display "WORD " WORD-ONE.
           EXIT PROGRAM.
       END PROGRAM lowernote.
