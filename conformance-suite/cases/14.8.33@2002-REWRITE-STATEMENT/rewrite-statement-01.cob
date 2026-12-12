      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2rw08_alt_key_order
      *> rules: [2002-GR-14.8.33.3-23]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR23 (cite.py: OK) - REWRITE of a record with
      *>   alternate keys: a) "When the value of a specific alternate
      *>   record key is not changed, the order of retrieval when that
      *>   key is the key of reference remains unchanged." b) when it
      *>   is changed and duplicates are permitted, "the record is
      *>   logically positioned last within the set of duplicate
      *>   records" with that value.
      *> §2002:14.8.29.3 GR23 (cite.py: OK): duplicates under the key
      *>   of reference are read "in the same order ... in which they
      *>   are released by execution of WRITE statements, or by
      *>   execution of REWRITE statements that create such duplicate
      *>   values"; GR29 (cite.py: OK): a random READ by an alternate
      *>   key finds "the first record in a sequence of duplicates
      *>   that was released to the operating environment".
      *> Written: 01/AA/PP, 02/BB/PP, 03/BB/PP (key/A1/A2).
      *>   BASE  A1 walk from AA: 01 02 03; A2 walk: 01 02 03.
      *>   LEG B REWRITE 01 with A1 AA -> BB: b) puts 01 LAST in the
      *>         BB set, after 02 and 03 although its prime key is
      *>         lowest: A1 walk 02 03 01. A2 (PP) is unchanged: a)
      *>         keeps 01 02 03. Random READ KEY A1 = BB: 02.
      *>   LEG C REWRITE 02 changing only R-D: neither alternate key
      *>         changes, so both orders remain (a): A1 02 03 01, A2
      *>         01 02 03. Random READ KEY A1 = BB: 02 still.
      *>   LEG D CLOSE and OPEN INPUT: the orders are the file's:
      *>         A1 02 03 01, A2 01 02 03.
      *> Fails if a changed key is placed by prime key (A1 01 02 03),
      *> or if a REWRITE that keeps a key repositions the record in
      *> that key's duplicate set (LEG B A2 02 03 01, or LEG C A1
      *> 03 01 02).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RW08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rw08.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-A1 WITH DUPLICATES
               ALTERNATE RECORD KEY IS R-A2 WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 R-KEY PIC X(2).
           05 R-A1  PIC X(2).
           05 R-A2  PIC X(2).
           05 R-D   PIC X(1).
       WORKING-STORAGE SECTION.
       01  W-TAG  PIC X(4).
       01  W-LINE.
           05 W-K1 PIC X(3).
           05 W-K2 PIC X(3).
           05 W-K3 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "01AAPPx" TO R. WRITE R.
           MOVE "02BBPPx" TO R. WRITE R.
           MOVE "03BBPPx" TO R. WRITE R.
           CLOSE F.
           OPEN I-O F.
           MOVE "BASE" TO W-TAG.
           PERFORM WALK-A1. PERFORM WALK-A2.
           MOVE "01" TO R-KEY.
           READ F KEY IS R-KEY INVALID KEY DISPLAY "B-READ-INV"
           END-READ.
           MOVE "BB" TO R-A1.
           REWRITE R INVALID KEY DISPLAY "B-RW-INV" END-REWRITE.
           MOVE "B" TO W-TAG.
           PERFORM WALK-A1. PERFORM WALK-A2. PERFORM RANDOM-A1.
           MOVE "02" TO R-KEY.
           READ F KEY IS R-KEY INVALID KEY DISPLAY "C-READ-INV"
           END-READ.
           MOVE "y" TO R-D.
           REWRITE R INVALID KEY DISPLAY "C-RW-INV" END-REWRITE.
           MOVE "C" TO W-TAG.
           PERFORM WALK-A1. PERFORM WALK-A2. PERFORM RANDOM-A1.
           CLOSE F.
           OPEN INPUT F.
           MOVE "D" TO W-TAG.
           PERFORM WALK-A1. PERFORM WALK-A2.
           CLOSE F.
           GOBACK.
       WALK-A1.
           MOVE "AA" TO R-A1.
           START F KEY IS NOT LESS THAN R-A1
               INVALID KEY DISPLAY "A1-START-INV"
           END-START.
           PERFORM READ-THREE.
           DISPLAY W-TAG " A1 " W-LINE.
       WALK-A2.
           MOVE "PP" TO R-A2.
           START F KEY IS NOT LESS THAN R-A2
               INVALID KEY DISPLAY "A2-START-INV"
           END-START.
           PERFORM READ-THREE.
           DISPLAY W-TAG " A2 " W-LINE.
       READ-THREE.
           MOVE SPACES TO W-LINE.
           READ F NEXT AT END MOVE "EOF" TO W-K1 END-READ.
           IF W-K1 = SPACES MOVE R-KEY TO W-K1 END-IF.
           READ F NEXT AT END MOVE "EOF" TO W-K2 END-READ.
           IF W-K2 = SPACES MOVE R-KEY TO W-K2 END-IF.
           READ F NEXT AT END MOVE "EOF" TO W-K3 END-READ.
           IF W-K3 = SPACES MOVE R-KEY TO W-K3 END-IF.
       RANDOM-A1.
           MOVE "BB" TO R-A1.
           READ F KEY IS R-A1 INVALID KEY DISPLAY "R-INV" END-READ.
           DISPLAY W-TAG " R  " R-KEY.
       END PROGRAM G2RW08.
      *>--- test
      *> id: g2rw06_same_record_area
      *> rules: [2002-GR-14.8.33.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR5 - "The logical record released by a
      *>   successful execution of the REWRITE statement is no longer
      *>   available in the record area unless file-name-1 or the
      *>   file-name associated with record-name-1 is specified in a
      *>   SAME RECORD AREA clause. The logical record is also
      *>   available as a record of other file-names referenced in the
      *>   same SAME RECORD AREA clause as file-name-1 or the file-name
      *>   associated with record-name-1, as well as the file
      *>   associated with record-name-1." (cite.py: OK)
      *> §2002:12.3.6.3 GR2 - the files of a record-area SAME clause
      *>   "share a memory area for processing the current logical
      *>   record"; the area "is available to the runtime element when
      *>   any file connector referenced by file-name-1, file-name-2,
      *>   ... is open" (cite.py: OK). F1 and K1 stay open across each
      *>   DISPLAY, so the area is available.
      *> Each leg displays the rewriting file's record and the record
      *> of the other file of its clause, after a successful REWRITE:
      *>   S1 sequential F1, REWRITE F1-REC (area set to BBBBB by a
      *>      MOVE): both F1-REC and F2-REC show BBBBB.
      *>   S2 sequential F1, REWRITE F1-REC FROM W-C ("CCCCC"; the
      *>      implicit MOVE fills the area, §2002:14.8.33.3 GR6):
      *>      both show CCCCC.
      *>   K1 indexed K1, REWRITE K1-REC (key 01, data ZZZ): both
      *>      K1-REC and K2-REC show 01ZZZ.
      *> Fails if a REWRITE clears or replaces the record area of a
      *> file named in SAME RECORD AREA, or if the released record is
      *> not visible as the other file's record. Every record is the
      *> same length (5), so no position beyond the released record
      *> is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RW06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2rw06a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "g2rw06b.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT K1 ASSIGN TO "g2rw06c.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K1-KEY.
           SELECT K2 ASSIGN TO "g2rw06d.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2
           SAME RECORD AREA FOR K1 K2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  K1.
       01  K1-REC.
           05 K1-KEY PIC X(2).
           05 K1-DAT PIC X(3).
       FD  K2.
       01  K2-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-C PIC X(5) VALUE "CCCCC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "AAAAA" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN I-O F1.
           READ F1.
           MOVE "BBBBB" TO F1-REC.
           REWRITE F1-REC.
           DISPLAY "S1 [" F1-REC "] [" F2-REC "]".
           CLOSE F1.
           OPEN I-O F1.
           READ F1.
           REWRITE F1-REC FROM W-C.
           DISPLAY "S2 [" F1-REC "] [" F2-REC "]".
           CLOSE F1.
           OPEN OUTPUT K1.
           MOVE "01AAA" TO K1-REC.
           WRITE K1-REC.
           CLOSE K1.
           OPEN I-O K1.
           MOVE "01" TO K1-KEY.
           READ K1 INVALID KEY DISPLAY "K1-READ-INV" END-READ.
           MOVE "ZZZ" TO K1-DAT.
           REWRITE K1-REC INVALID KEY DISPLAY "K1-RW-INV" END-REWRITE.
           DISPLAY "K1 [" K1-REC "] [" K2-REC "]".
           CLOSE K1.
           GOBACK.
       END PROGRAM G2RW06.
      *>--- test
      *> id: g2rw07_from_move_then_rewrite
      *> rules: [2002-GR-14.8.33.3-6, 2002-GR-14.8.33.3-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR6 - REWRITE record-name-1 FROM is "MOVE
      *>   identifier-1 TO record-name-1" or "MOVE literal-1 TO
      *>   record-name-1" "according to the rules specified for the
      *>   MOVE statement", then "The same REWRITE statement without
      *>   the FROM phrase." (cite.py: OK). Each leg rewrites the one
      *>   record of its file, closes it, reopens it INPUT, READs it
      *>   and displays the record BEFORE the CLOSE: §2002:14.8.33.3
      *>   GR5 releases the record from the area at REWRITE and
      *>   §2002:14.8.6.3 GR7 makes the area unavailable after CLOSE
      *>   (no SAME RECORD AREA here), so only a just-READ record is
      *>   defined content. §2002:14.8.33.3 GR16 ('44' when the size
      *>   differs from the record being replaced) does not fire for
      *>   the 2-byte W-2, the literal 42, the 5-byte W-NE or the one
      *>   space character of GR7: GR6 b) makes the statement executed
      *>   the REWRITE without FROM, whose record is record-name-1.
      *>   The file content shows the MOVE's result:
      *>   M1 R-A X(5) FROM W-2 X(2) "AB": alphanumeric receiver, left
      *>      aligned, space filled (§2002:14.8.24.3 GR4a: [AB   ].
      *>   M2 R-N 9(5) FROM W-NE PIC 9,999 holding "1,234": a numeric-
      *>      edited sender to a numeric receiver is de-edited
      *>      (§2002:14.8.24.3 GR3), so the record is [01234], not the
      *>      edited characters. Fails if FROM copies bytes.
      *>   M3 R-N FROM the literal 42: numeric, zero filled: [00042].
      *> §2002:14.8.33.3 GR7 - "The figurative constant SPACE when
      *>   specified in the REWRITE statement references one
      *>   alphanumeric space character." (cite.py: OK). MOVE of that
      *>   one character to an alphanumeric receiver fills the rest
      *>   with spaces (GR4 a):
      *>   S1 R-A (holding "AB   ") FROM SPACE: [     ].
      *>   S2 the group record G-REC (holding "12345") FROM SPACE: a
      *>      group move is an alphanumeric move (§2002:14.8.24.3 GR2):
      *>      [     ].
      *> Fails if the FROM phrase is not moved first, or not by the
      *> MOVE rules, or if SPACE does not fill the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RW07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "g2rw07a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FN ASSIGN TO "g2rw07n.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FG ASSIGN TO "g2rw07g.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  R-A PIC X(5).
       FD  FN.
       01  R-N PIC 9(5).
       FD  FG.
       01  G-REC.
           05 G-N PIC 9(3).
           05 G-X PIC X(2).
       WORKING-STORAGE SECTION.
       01  W-2  PIC X(2) VALUE "AB".
       01  W-NE PIC 9,999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA.
           MOVE "QQQQQ" TO R-A.
           WRITE R-A.
           CLOSE FA.
           OPEN OUTPUT FN.
           MOVE 99999 TO R-N.
           WRITE R-N.
           CLOSE FN.
           OPEN OUTPUT FG.
           MOVE 123 TO G-N.
           MOVE "45" TO G-X.
           WRITE G-REC.
           CLOSE FG.
           OPEN I-O FA. READ FA.
           REWRITE R-A FROM W-2.
           CLOSE FA.
           OPEN INPUT FA. READ FA.
           DISPLAY "M1 [" R-A "]".
           CLOSE FA.
           MOVE 1234 TO W-NE.
           OPEN I-O FN. READ FN.
           REWRITE R-N FROM W-NE.
           CLOSE FN.
           OPEN INPUT FN. READ FN.
           DISPLAY "M2 [" R-N "] " W-NE.
           CLOSE FN.
           OPEN I-O FN. READ FN.
           REWRITE R-N FROM 42.
           CLOSE FN.
           OPEN INPUT FN. READ FN.
           DISPLAY "M3 [" R-N "]".
           CLOSE FN.
           OPEN I-O FA. READ FA.
           REWRITE R-A FROM SPACE.
           CLOSE FA.
           OPEN INPUT FA. READ FA.
           DISPLAY "S1 [" R-A "]".
           CLOSE FA.
           OPEN I-O FG. READ FG.
           REWRITE G-REC FROM SPACE.
           CLOSE FG.
           OPEN INPUT FG. READ FG.
           DISPLAY "S2 [" G-REC "]".
           CLOSE FG.
           GOBACK.
       END PROGRAM G2RW07.
      *>--- test
      *> id: g2rw09_from_user_defined_numeric_function
      *> rules: [2002-GR-14.8.33.3-6, 2002-SR-14.8.33.2-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5645. §2002:14.8.33.2 SR9 - "If identifier-1
      *>   references an intrinsic function and the FILE phrase is
      *>   not specified, identifier-1 shall reference an
      *>   alphanumeric, boolean, or national function." (cite.py:
      *>   OK). The restriction is on an INTRINSIC function; a
      *>   user-defined function is a sender the MOVE rules alone
      *>   judge. §2002:14.8.33.2 SR6 - "If record-name-1 is
      *>   specified, identifier-1 or literal-1 shall be valid as a
      *>   sending operand in a MOVE statement specifying
      *>   record-name-1 as the receiving operand." (cite.py: OK):
      *>   a numeric item to an alphanumeric record is a valid MOVE.
      *>   §2002:14.8.33.3 GR6 makes REWRITE R FROM x the MOVE of x
      *>   to R and then the REWRITE. So REWRITE R FROM FUNCTION
      *>   G2RW09N, whose result is PIC 9(3) holding 42, is accepted
      *>   and replaces the record "AAA" with the MOVE's result, the
      *>   integer 42 stored in three characters: [042]. (COBOL-2014
      *>   restates the rule for "a function": §2014:14.9.33.2 SR8,
      *>   so the program is refused there, wiseowl/diagnostics.)
      *>   Fails if the compiler refuses the program, or if the
      *>   record is not [042].
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2RW09N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       MAIN-F.
           MOVE 42 TO RES
           GOBACK.
       END FUNCTION G2RW09N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RW09.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2RW09N.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rw09f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAA" TO R
           WRITE R
           CLOSE F
           OPEN I-O F
           READ F
           REWRITE R FROM FUNCTION G2RW09N
           DISPLAY "RW=" FS
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "R1=[" R "]"
           CLOSE F
           GOBACK.
       END PROGRAM G2RW09.
      *>--- test
      *> id: g2rw01_from_own_record
      *> rules: [2002-SR-14.8.33.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.33.2 SR1 - "Record-name-1 and identifier-1 shall
      *>   not reference the same storage area." (cite.py: OK)
      *>   REWRITE G2RW01-R FROM G2RW01-R names the record itself as
      *>   identifier-1: the same storage area. The program shall be
      *>   refused at the REWRITE line. Fails if it compiles.
      *>   The second leg (another record of the same FD, which
      *>   implicitly redefines the same area) is g2rw02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RW01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rw01.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  G2RW01-R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
           REWRITE G2RW01-R FROM G2RW01-R.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: g2rw02_from_other_record_of_fd
      *> rules: [2002-SR-14.8.33.2-1]
      *> portable: unverified
      *>---
      *> §2002:14.8.33.2 SR1 - "Record-name-1 and identifier-1 shall
      *>   not reference the same storage area." (cite.py: OK)
      *>   G2RW02-A and G2RW02-B are both record description entries
      *>   of FD F, so each is a redefinition of the one record area
      *>   (§2002:13.16.31.3 GR3 "Multiple level 1 entries subordinate
      *>   to a CD, FD, or SD entry represent implicit redefinitions of
      *>   the same area", cite.py: OK). REWRITE G2RW02-A
      *>   FROM G2RW02-B therefore names the same storage area under
      *>   another name and shall be refused at the REWRITE line.
      *>   Fails if it compiles (a check that compares only names,
      *>   as g2rw01 alone would allow, misses this leg).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RW02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rw02.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  G2RW02-A PIC X(4).
       01  G2RW02-B PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
           REWRITE G2RW02-A FROM G2RW02-B.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: g2rw03_from_sender_validity
      *> rules: [2002-SR-14.8.33.2-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.33.2 SR6 - "If record-name-1 is specified,
      *>   identifier-1 or literal-1 shall be valid as a sending
      *>   operand in a MOVE statement specifying record-name-1 as the
      *>   receiving operand." (cite.py: OK). The 2002 MOVE rules
      *>   decide validity: §2002:14.8.24.2 SR5 forbids only SPACE to
      *>   a numeric item, and SR8 sends every other case to table 17
      *>   (cite.py: OK each), where an alphanumeric sender to a
      *>   numeric receiver is "Yes". Table 18 (§2002:14.8.24.3 GR5,
      *>   cite.py: OK) makes an ALL alphanumeric literal, and
      *>   HIGH-VALUE, LOW-VALUE and QUOTE moved to a numeric receiver,
      *>   alphanumeric. So every REWRITE FROM below is valid at 2002
      *>   and the program shall be accepted.
      *> The record G2RW03-N is PIC 9(5), one record 11111 written
      *> first. Each leg rewrites it and reads it back:
      *>   L1 FROM ALL "7": an alphanumeric figurative sender to a
      *>      numeric record; GR4 b) 3. b. gives it the receiver's 5
      *>      digits, replicated: 77777.
      *>   L2 FROM CN, a numeric item of the record of an output CD
      *>      (identifier-1 may be any data item; the CD record is
      *>      one, §2002:13.16.31.3 GR3). CN = 456, an integer moved to
      *>      9(5) aligns by the decimal point with zero fill: 00456.
      *>   L3 FROM W-X, an alphanumeric item "123": GR4 b) 3. a.
      *>      treats it as a 3-digit unsigned integer: 00123.
      *>   L4 FROM HIGH-VALUE, LOW-VALUE and QUOTE: valid senders
      *>      (table 18, table 17), compiled but on a path never
      *>      executed, because their content fails the numeric class
      *>      test and GR4 b) leaves such a MOVE undefined. The
      *>      program's acceptance is the leg; N stays 00123.
      *> Each value is displayed by READ-BACK after its READ and
      *> before its CLOSE: §2002:14.8.33.3 GR5 releases the record
      *> from the area at REWRITE and §2002:14.8.6.3 GR7 makes the
      *> area unavailable after CLOSE (F is in no SAME RECORD AREA),
      *> so only a just-READ record is defined content.
      *> §2002:14.8.33.3 GR16 ('44' when the size differs from the
      *> record being replaced) does not fire for the 3-byte senders
      *> CN and W-X: GR6 b) makes the statement executed the REWRITE
      *> without FROM, whose record is record-name-1 (5 bytes).
      *> Fails if any of these forms is refused, or the implicit MOVE
      *> does not follow the MOVE rules. The facility of the CD draws
      *> the obsolete warning COBOL0903 (§2002:G.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RW03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rw03.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  G2RW03-N PIC 9(5).
       WORKING-STORAGE SECTION.
       01  W-X     PIC X(3) VALUE "123".
       01  W-NEVER PIC X VALUE "N".
       01  W-TAG   PIC X(2).
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT.
       01  CREC.
           05 CA PIC A(3).
           05 CN PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE 11111 TO G2RW03-N.
           WRITE G2RW03-N.
           CLOSE F.
           OPEN I-O F.
           READ F.
           REWRITE G2RW03-N FROM ALL "7".
           CLOSE F.
           MOVE "L1" TO W-TAG.
           PERFORM READ-BACK.
           MOVE 456 TO CN.
           OPEN I-O F.
           READ F.
           REWRITE G2RW03-N FROM CN.
           CLOSE F.
           MOVE "L2" TO W-TAG.
           PERFORM READ-BACK.
           OPEN I-O F.
           READ F.
           REWRITE G2RW03-N FROM W-X.
           CLOSE F.
           MOVE "L3" TO W-TAG.
           PERFORM READ-BACK.
           IF W-NEVER = "Y"
               OPEN I-O F
               READ F
               REWRITE G2RW03-N FROM HIGH-VALUE
               READ F
               REWRITE G2RW03-N FROM LOW-VALUE
               READ F
               REWRITE G2RW03-N FROM QUOTE
               CLOSE F
           END-IF.
           MOVE "L4" TO W-TAG.
           PERFORM READ-BACK.
           GOBACK.
       READ-BACK.
           OPEN INPUT F.
           READ F.
           DISPLAY W-TAG " N=[" G2RW03-N "]".
           CLOSE F.
       END PROGRAM G2RW03.
      *>--- test
      *> id: g2rw04_from_space_to_numeric_record
      *> rules: [2002-SR-14.8.33.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.33.2 SR6 - identifier-1 or literal-1 "shall be
      *>   valid as a sending operand in a MOVE statement specifying
      *>   record-name-1 as the receiving operand" (cite.py: OK).
      *>   §2002:14.8.24.2 SR5: "The figurative constant SPACE shall
      *>   not be moved to a numeric or numeric-edited item." (cite.py:
      *>   OK). The record G2RW04-N is PIC 9(5), so REWRITE G2RW04-N
      *>   FROM SPACE is invalid and shall be refused at the REWRITE
      *>   line. The accepted side of SR6 is g2rw03. Fails if it
      *>   compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RW04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rw04.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  G2RW04-N PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
           REWRITE G2RW04-N FROM SPACE.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: g2rw05_from_alphabetic_cd_item
      *> rules: [2002-SR-14.8.33.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.33.2 SR6 - identifier-1 "shall be valid as a
      *>   sending operand in a MOVE statement specifying record-name-1
      *>   as the receiving operand" (cite.py: OK). CA is an alphabetic
      *>   item of the record of an output CD; §2002:14.8.24.2 SR8
      *>   sends the move to table 17 (cite.py: OK), where an
      *>   alphabetic sender to a numeric receiver is "No". REWRITE
      *>   G2RW05-N (PIC 9(3)) FROM CA shall be refused at the REWRITE
      *>   line; the valid CD sender CN is g2rw03 L2. Fails if it
      *>   compiles. The CD draws COBOL0903 (§2002:G.2) besides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RW05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rw05.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  G2RW05-N PIC 9(3).
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT.
       01  CREC.
           05 CA PIC A(3).
           05 CN PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O F.
           READ F AT END CONTINUE END-READ.
           REWRITE G2RW05-N FROM CA.
           CLOSE F.
           STOP RUN.
