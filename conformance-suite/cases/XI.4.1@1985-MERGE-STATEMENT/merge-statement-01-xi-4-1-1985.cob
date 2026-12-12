      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XI_4_1_2
      *> rules: [1985-FMT-XI.4.1.2]
      *> portable: unverified
      *>---
      *> §1985:XI.4.1.2 (THE MERGE STATEMENT). A refusal: the rule
      *> forbids line 24 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MRGTST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SRT ASSIGN TO SORTWK.
000700     SELECT IN1 ASSIGN TO INFILE1.
000800     SELECT IN2 ASSIGN TO INFILE2.
000900     SELECT OUT1 ASSIGN TO OUTFILE.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 SD  SRT.
001300 01  SRT-REC.
001400     05  SK PIC X(4).
001500     05  FILLER PIC X(76).
001600 FD  IN1 LABEL RECORDS ARE STANDARD.
001700 01  IN1-REC PIC X(80).
001800 FD  IN2 LABEL RECORDS ARE STANDARD.
001900 01  IN2-REC PIC X(80).
002000 FD  OUT1 LABEL RECORDS ARE STANDARD.
002100 01  OUT1-REC PIC X(80).
002200 PROCEDURE DIVISION.
002300 P1.
002400     MERGE SRT ON ASCENDING KEY SK USING IN1 GIVING OUT1.
002500     STOP RUN.
      *>--- test
      *> id: w85_1985-GR-XI_4_1_4-5a
      *> rules: [1985-FMT-XI.4.1.2, 1985-GR-XI.4.1.4-5]
      *> accept: [85]
      *>---
      *> §1985:XI.4.1.4 GR5 (THE MERGE STATEMENT): "The
      *>   collating sequence that applies to the comparison
      *>   of the nonnumeric key data items specified is
      *>   determined at the beginning of the execution of the
      *>   MERGE statement in the following order of
      *>   precedence:" a. "First, the collating sequence
      *>   established by the COLLATING SEQUENCE phrase, if
      *>   specified, in that MERGE statement." b. "Second,
      *>   the collating sequence established as the program
      *>   collating sequence."
      *> The only sequence a portable program can fix for
      *>   every character is STANDARD-1 or STANDARD-2
      *>   (§1985:VI.4.5.4 GR4a: "the character code set or
      *>   collating sequence identified is that defined in
      *>   American National Standard X3.4-1977"): the 7-bit
      *>   code, whose ascending order is digits, then upper
      *>   case, then lower case. The native sequence of an
      *>   EBCDIC machine orders them lower case, upper case,
      *>   digits, so a MERGE that read the native sequence
      *>   would return a different order.
      *> This test, GR5b and the general format 1985-FMT-
      *>   XI.4.1.2 (MERGE file-name-1 ON ASCENDING KEY data-
      *>   name-1 USING file-name-2 file-name-3 GIVING file-
      *>   name-4): no COLLATING SEQUENCE phrase, so the
      *>   program collating sequence (STANDARD-1, named in
      *>   the OBJECT-COMPUTER paragraph) applies. The input
      *>   files are in ascending STANDARD-1 order (0 B b and
      *>   1 A a), as the MERGE statement requires of its
      *>   inputs (§1985:XI.4.1.4 GR6: "The results of the
      *>   merge operation are undefined unless the records in
      *>   the files referenced by file-name-2 and file-name-3
      *>   are ordered as described in the ASCENDING or
      *>   DESCENDING KEY phrases associated with the MERGE
      *>   statement."), so the merged file holds 0 1 A B a b
      *>   in that order: 01ABab. A native EBCDIC order would
      *>   interleave them differently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85MRGA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "w85mrga.tmp".
           SELECT F1 ASSIGN TO "w85mrga1.dat".
           SELECT F2 ASSIGN TO "w85mrga2.dat".
           SELECT F3 ASSIGN TO "w85mrga3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  MF.
       01  MREC.
           05  MKEY PIC X.
       FD  F1.
       01  F1-REC PIC X.
       FD  F2.
       01  F2-REC PIC X.
       FD  F3.
       01  F3-REC PIC X.
       WORKING-STORAGE SECTION.
       01  RESULT-LINE PIC X(6) VALUE SPACES.
       01  IX PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "0" TO F1-REC.
           WRITE F1-REC.
           MOVE "B" TO F1-REC.
           WRITE F1-REC.
           MOVE "b" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "1" TO F2-REC.
           WRITE F2-REC.
           MOVE "A" TO F2-REC.
           WRITE F2-REC.
           MOVE "a" TO F2-REC.
           WRITE F2-REC.
           CLOSE F2.
           MERGE MF ON ASCENDING KEY MKEY
               USING F1 F2 GIVING F3.
           OPEN INPUT F3.
           PERFORM 6 TIMES
               ADD 1 TO IX
               READ F3 AT END MOVE "?" TO F3-REC END-READ
               MOVE F3-REC TO RESULT-LINE (IX:1)
           END-PERFORM.
           CLOSE F3.
           DISPLAY "M=" RESULT-LINE.
           EXIT PROGRAM.
       END PROGRAM W85MRGA.
      *>--- test
      *> id: g85_f27_01
      *> rules: [1985-GR-XI.4.1.4-1]
      *> accept: [85]
      *>---
      *> §1985:XI.4.1.4 GR1 - MERGE merges all records contained on
      *> file-name-2 and every file-name-3: three ordered input files
      *> (3, 2 and 1 records) are merged GIVING a fourth file, which is
      *> read back. Fails if any record of any USING file is dropped or
      *> duplicated (the COUNT line and the record lines), or if the
      *> records of the second or third file are not merged in. The
      *> keys are distinct, so GR4's tie order is never consulted.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2701.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g85f2701a.dat".
           SELECT F2 ASSIGN TO "g85f2701b.dat".
           SELECT F3 ASSIGN TO "g85f2701c.dat".
           SELECT F4 ASSIGN TO "g85f2701d.dat".
           SELECT SM ASSIGN TO "g85f2701s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC        PIC X(2).
       FD  F2.
       01  F2-REC        PIC X(2).
       FD  F3.
       01  F3-REC        PIC X(2).
       FD  F4.
       01  F4-REC        PIC X(2).
       SD  SM.
       01  SM-REC.
           05  S-KEY     PIC X.
           05  S-FILE    PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-SW        PIC X VALUE "N".
       01  REC-COUNT     PIC 9 VALUE 0.
       01  REC-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "A1" TO F1-REC WRITE F1-REC.
           MOVE "C1" TO F1-REC WRITE F1-REC.
           MOVE "E1" TO F1-REC WRITE F1-REC.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "B2" TO F2-REC WRITE F2-REC.
           MOVE "F2" TO F2-REC WRITE F2-REC.
           CLOSE F2.
           OPEN OUTPUT F3.
           MOVE "D3" TO F3-REC WRITE F3-REC.
           CLOSE F3.
           MERGE SM ON ASCENDING KEY S-KEY
               USING F1 F2 F3
               GIVING F4.
           OPEN INPUT F4.
           PERFORM UNTIL EOF-SW = "Y"
               READ F4
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END
                       ADD 1 TO REC-COUNT
                       DISPLAY F4-REC
               END-READ
           END-PERFORM.
           CLOSE F4.
           MOVE REC-COUNT TO REC-COUNT-E
           DISPLAY "COUNT " REC-COUNT-E.
           EXIT PROGRAM.
       END PROGRAM G85F2701.
      *>--- test
      *> id: 1985-GR-XI_4_1_4-11
      *> rules: [1985-GR-XI.4.1.4-11]
      *> accept: [85]
      *>---
      *> §1985:XI.4.1.4 GR11 (THE MERGE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "IN1".
           SELECT IN2 ASSIGN TO "IN2".
           SELECT OUTF ASSIGN TO "OUTF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
           SELECT MW ASSIGN TO "MW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(3).
       FD  IN2.
       01  IN2-REC PIC X(3).
       FD  OUTF.
       01  OUT-REC PIC X(3).
       SD  MW.
       01  MW-REC.
           05  MW-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       77  RK PIC 9(4).
       77  EOF-SW PIC X VALUE "N".
       01  RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1.
           MOVE "AAA" TO IN1-REC.
           WRITE IN1-REC.
           MOVE "CCC" TO IN1-REC.
           WRITE IN1-REC.
           CLOSE IN1.
           OPEN OUTPUT IN2.
           MOVE "BBB" TO IN2-REC.
           WRITE IN2-REC.
           CLOSE IN2.
           MERGE MW ON ASCENDING KEY MW-KEY
               USING IN1 IN2 GIVING OUTF.
           MOVE RK TO RK-E
           DISPLAY RK-E.
           OPEN INPUT OUTF.
           PERFORM READ-PARA UNTIL EOF-SW = "Y".
           CLOSE OUTF.
           EXIT PROGRAM.
       READ-PARA.
           READ OUTF AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N" DISPLAY OUT-REC.
       END PROGRAM MRGTST.
      *>--- test
      *> id: pb6755-merge-giving-failed-write-use-85
      *> rules: [1985-GR-XI.4.1.4-11]
      *> accept: [85]
      *>---
      *> kb/Work PB6755 - COBOL-85: the implicit WRITE of a MERGE GIVING file fails and a USE procedure applies.
      *> §1985:XI.4.1.4 GR11 performs the implicit functions "such that any associated USE AFTER EXCEPTION/ERROR
      *> procedures are executed": the procedure runs once per failed WRITE (the merged records AA01, AA03, BB02,
      *> BB04 repeat each prime key once, §1985:XI.4.1.4 GR4a; status 21, the sequence error of a sequentially
      *> accessed indexed file, §1985:IX.1.3.4), touching neither F3 nor its record area (GR10). It returns, the MERGE
      *> writes the remaining records (GR11b) and closes F3 (GR11c), so the program's OPEN INPUT answers 00 and F3
      *> holds AA01 and BB02. docs/conformance/3/D-SORT-IMPLICIT-TRANSFERS.md (e). An OPEN answering 41 (and a third
      *> USE line) means the MERGE left the file open.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6755B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6755B.tmp".
           SELECT F1 ASSIGN TO "PB6755B1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB6755B2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT F3 ASSIGN TO "PB6755B3.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK3 FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC XX.
           05  SV PIC XX.
       FD  F1.
       01  FR1.
           05  IK PIC XX.
           05  IV PIC XX.
       FD  F2.
       01  FR2.
           05  IK2 PIC XX.
           05  IV2 PIC XX.
       FD  F3.
       01  FR3.
           05  IK3 PIC XX.
           05  IV3 PIC XX.
       WORKING-STORAGE SECTION.
       01  S3 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F3-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F3.
       F3-ERR-1.
           DISPLAY "USE S3=" S3.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           MOVE "AA01" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           MOVE "BB02" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "AA03" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           MOVE "BB04" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           CLOSE F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3.
           DISPLAY "MERGE S3=" S3.
           OPEN INPUT F3.
           DISPLAY "OPEN S3=" S3.
           MOVE SPACES TO FR3.
           PERFORM UNTIL FR3 = "ZZZZ"
               READ F3 AT END MOVE "ZZZZ" TO FR3 END-READ
               DISPLAY "F3=" FR3
           END-PERFORM.
           CLOSE F3.
           EXIT PROGRAM.
       END PROGRAM PB6755B.
      *>--- test
      *> id: pb6755-merge-giving-failed-write-closes-85
      *> rules: [1985-GR-XI.4.1.4-11, 1985-GR-XI.4.4.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6755 - COBOL-85: the implicit WRITE of a GIVING file fails and no USE procedure applies. The merged
      *> records are AA01, AA03, BB02, BB04 (§1985:XI.4.1.4 GR4a: equal keys in the order of the USING files), so the
      *> sequentially written indexed F3 meets a repeated prime key twice. §1985:XI.4.1.4 GR11 terminates nothing
      *> (the sentence "otherwise the MERGE statement is terminated" is §2002:14.8.23.3 GR12b, with no 1985
      *> counterpart): each failed WRITE is "unsuccessful and the file is not affected" (§1985:IX.1.3.5), the MERGE
      *> writes the remaining records (GR11b) and closes F3 as if by CLOSE (GR11c). So S3 holds the as-if CLOSE's 00,
      *> the program's own CLOSE answers 42, and F3 holds AA01 and BB02. The SORT GIVING sibling (§1985:XI.4.4.4
      *> GR12, DUPLICATES IN ORDER for the same record order, GR3) does the same. docs/conformance/3/
      *> D-SORT-IMPLICIT-TRANSFERS.md (e). A MERGE terminated at the failed write (the 2002 rule) prints CLOSE 00 and
      *> one record; a MERGE that stopped writing but closed prints CLOSE 42 and one record.
      *> Not a portable test (kb/Work PB6880): the program's own CLOSE of the closed F3 ends '42', a critical status
      *> (§1985:IX.1.3.4), and the program goes on; what a run unit does next is the implementor's (§1985:C.2 item 43).
      *> The failed WRITE itself ('21') is not critical, so its sibling pb6755-merge-giving-failed-write-use-85 stays portable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6755A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6755A.tmp".
           SELECT F1 ASSIGN TO "PB6755A1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB6755A2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT F3 ASSIGN TO "PB6755A3.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK3 FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC XX.
           05  SV PIC XX.
       FD  F1.
       01  FR1.
           05  IK PIC XX.
           05  IV PIC XX.
       FD  F2.
       01  FR2.
           05  IK2 PIC XX.
           05  IV2 PIC XX.
       FD  F3.
       01  FR3.
           05  IK3 PIC XX.
           05  IV3 PIC XX.
       WORKING-STORAGE SECTION.
       01  S3 PIC XX.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1.
           MOVE "AA01" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           MOVE "BB02" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "AA03" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           MOVE "BB04" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           CLOSE F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3.
           DISPLAY "MERGE S3=" S3.
           CLOSE F3.
           DISPLAY "MERGE CLOSE S3=" S3.
           PERFORM LIST-F3.
           SORT SW ASCENDING KEY SK WITH DUPLICATES IN ORDER
               USING F1 F2 GIVING F3.
           DISPLAY "SORT S3=" S3.
           CLOSE F3.
           DISPLAY "SORT CLOSE S3=" S3.
           PERFORM LIST-F3.
           EXIT PROGRAM.
       LIST-F3.
           OPEN INPUT F3.
           DISPLAY "OPEN S3=" S3.
           MOVE SPACES TO FR3.
           PERFORM UNTIL FR3 = "ZZZZ"
               READ F3 AT END MOVE "ZZZZ" TO FR3 END-READ
               DISPLAY "F3=" FR3
           END-PERFORM.
           CLOSE F3.
       END PROGRAM PB6755A.
