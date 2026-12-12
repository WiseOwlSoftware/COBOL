      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-18
      *> rules: [1985-GR-VIII.4.4.4-18]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR18 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO RELDISK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           RECORD CONTAINS 10 CHARACTERS.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       77  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE "FIRSTREC01" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           MOVE "SECONDRC02" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           READ RFILE AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N" DISPLAY RREC.
           READ RFILE AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N" DISPLAY RREC.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM RELOPN.
      *>--- test
      *> id: g85_bf25_02
      *> rules: [1985-GR-VIII.4.4.4-18]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.4.4 GR18 - the record sizes of a relative file are
      *> established when the file is created and are not changed by a
      *> later OPEN through a description of another size.
      *  GR18: "The minimum and maximum record sizes for a file are
      *  established at the time the file is created and must not
      *  subsequently be changed." GR15: "The successful execution of
      *  an OPEN statement with the OUTPUT phrase creates the file.
      *  After the successful creation of a file, that file contains
      *  no data records." GR8: a file attribute conflict makes the
      *  OPEN unsuccessful, and "The implementor defines which of the
      *  fixed file attributes are validated"; WiseOwl COBOL validates
      *  a relative file's minimum and maximum record size
      *  (docs/conformance/7/DOC-A.1-129.md), so such a conflict is
      *  status 39 (§1985:VIII.1.3.4). GR19: an unsuccessful OPEN
      *  leaves "the physical file is not affected".
      *  S1  OPEN OUTPUT F-MAKE creates the file: sizes 20/20. 00.
      *  S2  OPEN I-O F-BIG (30-character records) over that file:
      *      the sizes would change, so 39 and the OPEN fails.
      *  S3  The file still has its creation sizes and records: F-MAKE
      *      opens 00 and reads ALPHA and BRAVO 00, then 10.
      *  S4  OPEN OUTPUT F-BIG is a new creation: sizes 30/30. 00.
      *  S5  Now the 20-character description conflicts: 39.
      *  S6  F-BIG reads its one record 00, then 10.
      *  A leg fails if a status differs, if the failed S2 OPEN
      *  altered the file, or if a re-creation kept the old sizes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2502.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-MAKE ASSIGN TO "g85bf2502.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS MK-ST.
           SELECT F-BIG ASSIGN TO "g85bf2502.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS BG-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F-MAKE
           RECORD CONTAINS 20 CHARACTERS.
       01  MK-REC PIC X(20).
       FD  F-BIG
           RECORD CONTAINS 30 CHARACTERS.
       01  BG-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01  MK-ST PIC XX.
       01  BG-ST PIC XX.
       01  N     PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F-MAKE.
           DISPLAY "S1-CREATE=" MK-ST.
           MOVE "ALPHA" TO MK-REC.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W1-INVALID".
           MOVE "BRAVO" TO MK-REC.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W2-INVALID".
           CLOSE F-MAKE.
           OPEN I-O F-BIG.
           DISPLAY "S2-IO-30=" BG-ST.
           IF BG-ST = "00"
               CLOSE F-BIG.
           OPEN INPUT F-MAKE.
           DISPLAY "S3-OPEN-20=" MK-ST.
           PERFORM READ-MAKE 3 TIMES.
           CLOSE F-MAKE.
           OPEN OUTPUT F-BIG.
           DISPLAY "S4-RECREATE=" BG-ST.
           MOVE "CHARLIE" TO BG-REC.
           WRITE BG-REC INVALID KEY DISPLAY "S4-W-INVALID".
           CLOSE F-BIG.
           OPEN INPUT F-MAKE.
           DISPLAY "S5-OPEN-20=" MK-ST.
           IF MK-ST = "00"
               CLOSE F-MAKE.
           OPEN INPUT F-BIG.
           DISPLAY "S6-OPEN-30=" BG-ST.
           MOVE ALL "*" TO BG-REC.
           READ F-BIG AT END DISPLAY "S6-UNEXPECTED-END".
           DISPLAY "S6-READ=" BG-ST " [" BG-REC "]".
           READ F-BIG AT END DISPLAY "S6-END=" BG-ST.
           CLOSE F-BIG.
           EXIT PROGRAM.
       READ-MAKE.
           ADD 1 TO N.
           MOVE ALL "*" TO MK-REC.
           READ F-MAKE AT END DISPLAY "S3-END=" MK-ST.
           IF MK-ST = "00"
               MOVE N TO N-E
               DISPLAY "S3-READ" N-E "=" MK-ST " [" MK-REC "]".
       END PROGRAM G85BF2502.
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-19
      *> rules: [1985-GR-VIII.4.4.4-19]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.4.4 GR19 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA-FILE ASSIGN TO "w85c8-a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS A-STATUS.
           SELECT RB-FILE ASSIGN TO "w85c8-b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS B-KEY
               FILE STATUS IS B-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  RA-FILE.
       01  RA-REC PIC X(8).
       FD  RB-FILE.
       01  RB-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  A-STATUS PIC XX VALUE "??".
       01  B-STATUS PIC XX VALUE "??".
       01  B-KEY PIC 9(4) VALUE 1.
       01  USE-COUNT PIC 9 VALUE ZERO.
       01  USE-COUNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RA-FILE.
       A-ERR-1.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE ON RA-FILE STATUS " A-STATUS.
       IO-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       IO-ERR-1.
           DISPLAY "USE ON I-O STATUS " B-STATUS.
       IN-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       IN-ERR-1.
           DISPLAY "USE ON INPUT STATUS " B-STATUS.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-ABSENT.
           MOVE "??" TO A-STATUS.
           OPEN INPUT RA-FILE.
           DISPLAY "OPEN INPUT RA ABSENT STATUS " A-STATUS.
           MOVE "??" TO A-STATUS.
           OPEN I-O RA-FILE.
           DISPLAY "OPEN I-O RA ABSENT STATUS " A-STATUS.
           MOVE "??" TO A-STATUS.
           OPEN INPUT RA-FILE.
           DISPLAY "OPEN INPUT RA AGAIN STATUS " A-STATUS.
           MOVE "??" TO B-STATUS.
           OPEN I-O RB-FILE.
           DISPLAY "OPEN I-O RB ABSENT STATUS " B-STATUS.
           MOVE "??" TO B-STATUS.
           OPEN INPUT RB-FILE.
           DISPLAY "OPEN INPUT RB ABSENT STATUS " B-STATUS.
       P-CREATE.
           OPEN OUTPUT RA-FILE.
           DISPLAY "OPEN OUTPUT RA STATUS " A-STATUS.
           MOVE "REC-0001" TO RA-REC.
           WRITE RA-REC.
           MOVE "REC-0002" TO RA-REC.
           WRITE RA-REC.
           CLOSE RA-FILE.
       P-OPEN-TWICE.
           OPEN INPUT RA-FILE.
           DISPLAY "OPEN INPUT RA STATUS " A-STATUS.
           MOVE "??" TO A-STATUS.
           OPEN OUTPUT RA-FILE.
           DISPLAY "OPEN OUTPUT RA WHILE OPEN STATUS " A-STATUS.
           READ RA-FILE.
           DISPLAY "READ 1 " RA-REC " STATUS " A-STATUS.
           READ RA-FILE.
           DISPLAY "READ 2 " RA-REC " STATUS " A-STATUS.
       P-LOCKED.
           CLOSE RA-FILE WITH LOCK.
           DISPLAY "CLOSE WITH LOCK STATUS " A-STATUS.
           MOVE "??" TO A-STATUS.
           OPEN INPUT RA-FILE.
           DISPLAY "OPEN INPUT RA LOCKED STATUS " A-STATUS.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE ON RA-FILE RAN " USE-COUNT-E " TIMES".
           EXIT PROGRAM.
       END PROGRAM W85C8.
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-19-use-85
      *> rules: [1985-GR-VIII.4.4.4-19]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-VIII_4_4_4-19. §1985:VIII.4.4.4 GR19: "If the execution of the OPEN statement
      *> is unsuccessful, the physical file is not affected and the following actions take place in the following order: a. A value
      *> is placed in the I-O status associated with file-name to indicate the condition that caused the OPEN statement to be
      *> unsuccessful. b. Any applicable USE AFTER EXCEPTION procedure is executed." The OPEN INPUT of the absent RA-FILE is
      *> unsuccessful (35, the one critical status of the run); the status is still ?? before the OPEN and 35 in the USE procedure
      *> (a before b), which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> §1985:VIII.4.4.4 GR19 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C8U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA-FILE ASSIGN TO "w85c8-a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS A-STATUS.
           SELECT RB-FILE ASSIGN TO "w85c8-b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS B-KEY
               FILE STATUS IS B-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  RA-FILE.
       01  RA-REC PIC X(8).
       FD  RB-FILE.
       01  RB-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  A-STATUS PIC XX VALUE "??".
       01  B-STATUS PIC XX VALUE "??".
       01  B-KEY PIC 9(4) VALUE 1.
       01  USE-COUNT PIC 9 VALUE ZERO.
       01  USE-COUNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RA-FILE.
       A-ERR-1.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE ON RA-FILE STATUS " A-STATUS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-ABSENT.
           DISPLAY "STATUS BEFORE " A-STATUS.
           OPEN INPUT RA-FILE.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: g85_bf24_02
      *> rules: [1985-GR-VIII.4.4.4-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.4.4 GR2 - "If the file connector associated with
      *> file-name is an external file connector, there is only one
      *> record area associated with the file connector for the run
      *> unit." A relative EXTERNAL file in random access, described in
      *> G85BF2402 and its contained G85BF2402S; the RELATIVE KEY is
      *> one external data item in both (§1985:VIII.2.3.4 GR1f).
      *> The caller OPENs it and MOVEs MAINMOVE01 into its record
      *> area; the contained program sees it (SUB-SEES=MAINMOVE01),
      *> WRITEs SUBWRITE02 as record 2 and leaves SUBMOVE-03 in the
      *> area; the caller sees that (MAIN-SEES=SUBMOVE-03) and WRITEs
      *> it as record 1. Read back: R1=SUBMOVE-03, R2=SUBWRITE02. A
      *> program-private record area fails SUB-SEES, MAIN-SEES and R1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2402.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "g85bf2402.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF IS EXTERNAL.
       01  RLF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  RK EXTERNAL PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RLF.
           MOVE "MAINMOVE01" TO RLF-REC.
           CALL "G85BF2402S".
           DISPLAY "MAIN-SEES=" RLF-REC.
           MOVE 1 TO RK.
           WRITE RLF-REC INVALID KEY DISPLAY "W1-INVALID".
           CLOSE RLF.
           OPEN INPUT RLF.
           MOVE 1 TO RK.
           READ RLF INVALID KEY DISPLAY "R1-INVALID".
           DISPLAY "R1=" RLF-REC.
           MOVE 2 TO RK.
           READ RLF INVALID KEY DISPLAY "R2-INVALID".
           DISPLAY "R2=" RLF-REC.
           CLOSE RLF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2402S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "g85bf2402.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF IS EXTERNAL.
       01  RLF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  RK EXTERNAL PIC 9(4).
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB-SEES=" RLF-REC.
           MOVE 2 TO RK.
           MOVE "SUBWRITE02" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W2-INVALID".
           MOVE "SUBMOVE-03" TO RLF-REC.
           EXIT PROGRAM.
       END PROGRAM G85BF2402S.
       END PROGRAM G85BF2402.
      *>--- test
      *> id: g85_bf24_07
      *> rules: [1985-GR-VIII.4.4.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.4.4 GR3 - "When a file is not in an open mode, no
      *> statement may be executed which references the file ...
      *> except for a MERGE statement with the USING or GIVING phrase,
      *> an OPEN statement, or a SORT statement with the USING or
      *> GIVING phrase." The relative file RLF, dynamic access:
      *>   OPEN OUTPUT RLF on a not-open file -> 00; records 1 CCC3,
      *>   2 AAA1, 3 BBB2 are written, RLF is closed.
      *>   SORT ... DESCENDING ... USING RLF GIVING SQ with both not
      *>   open; it leaves both not open (§1985:XI.4.4.4 GR6), so
      *>   OPEN I-O RLF and OPEN INPUT SQ each give 00 (an open file
      *>   gives 41); record 2 is still AAA1; SQ holds CCC3 BBB2 AAA1.
      *> Last, the forbidden form: a START on RLF after it is closed.
      *> §1985:VIII.1.3.4 4f sets I-O status 47 for a READ or START on
      *> a file not open in the input or I-O mode, shown by the USE
      *> procedure (USE-RLF=47). A 4x status is critical, so what
      *> follows the USE procedure is the implementor's; nothing after
      *> it is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2407.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "g85bf2407r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT SQ ASSIGN TO "g85bf2407s.dat"
               FILE STATUS IS ST-S.
           SELECT SW ASSIGN TO "g85bf2407w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RLF-REC PIC X(4).
       FD  SQ.
       01  SQ-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK   PIC 9(4).
       01  ST-R PIC XX.
       01  ST-S PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RLF.
       R-ERR-PARA.
           DISPLAY "USE-RLF=" ST-R.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RLF.
           DISPLAY "OPEN-RLF=" ST-R.
           MOVE 1 TO RK.
           MOVE "CCC3" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W1-INVALID".
           MOVE 2 TO RK.
           MOVE "AAA1" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W2-INVALID".
           MOVE 3 TO RK.
           MOVE "BBB2" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W3-INVALID".
           CLOSE RLF.
           SORT SW ON DESCENDING KEY SW-KEY USING RLF GIVING SQ.
           OPEN I-O RLF.
           DISPLAY "OPEN-RLF2=" ST-R.
           MOVE 2 TO RK.
           READ RLF INVALID KEY DISPLAY "R2-INVALID".
           DISPLAY "RLF2=" RLF-REC.
           CLOSE RLF.
           OPEN INPUT SQ.
           DISPLAY "OPEN-SQ=" ST-S.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ1=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ2=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ3=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF".
           CLOSE SQ.
           MOVE 1 TO RK.
           START RLF KEY IS EQUAL TO RK.
           EXIT PROGRAM.
       END PROGRAM G85BF2407.
      *>--- test
      *> id: g85_bf24_07-use-85
      *> rules: [1985-GR-VIII.4.4.4-3]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_bf24_07: its one critical status (47, the last I-O statement) is displayed by
      *> the USE procedure of RLF, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the
      *> implementor).
      *> §1985:VIII.4.4.4 GR3 - "When a file is not in an open mode, no
      *> statement may be executed which references the file ...
      *> except for a MERGE statement with the USING or GIVING phrase,
      *> an OPEN statement, or a SORT statement with the USING or
      *> GIVING phrase." The relative file RLF, dynamic access:
      *>   OPEN OUTPUT RLF on a not-open file -> 00; records 1 CCC3,
      *>   2 AAA1, 3 BBB2 are written, RLF is closed.
      *>   SORT ... DESCENDING ... USING RLF GIVING SQ with both not
      *>   open; it leaves both not open (§1985:XI.4.4.4 GR6), so
      *>   OPEN I-O RLF and OPEN INPUT SQ each give 00 (an open file
      *>   gives 41); record 2 is still AAA1; SQ holds CCC3 BBB2 AAA1.
      *> Last, the forbidden form: a START on RLF after it is closed.
      *> §1985:VIII.1.3.4 4f sets I-O status 47 for a READ or START on
      *> a file not open in the input or I-O mode, shown by the USE
      *> procedure (USE-RLF=47). A 4x status is critical, so what
      *> follows the USE procedure is the implementor's; nothing after
      *> it is displayed.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2407U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "g85bf2407r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT SQ ASSIGN TO "g85bf2407s.dat"
               FILE STATUS IS ST-S.
           SELECT SW ASSIGN TO "g85bf2407w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RLF-REC PIC X(4).
       FD  SQ.
       01  SQ-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05 SW-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK   PIC 9(4).
       01  ST-R PIC XX.
       01  ST-S PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RLF.
       R-ERR-PARA.
           DISPLAY "USE-RLF=" ST-R.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RLF.
           DISPLAY "OPEN-RLF=" ST-R.
           MOVE 1 TO RK.
           MOVE "CCC3" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W1-INVALID".
           MOVE 2 TO RK.
           MOVE "AAA1" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W2-INVALID".
           MOVE 3 TO RK.
           MOVE "BBB2" TO RLF-REC.
           WRITE RLF-REC INVALID KEY DISPLAY "W3-INVALID".
           CLOSE RLF.
           SORT SW ON DESCENDING KEY SW-KEY USING RLF GIVING SQ.
           OPEN I-O RLF.
           DISPLAY "OPEN-RLF2=" ST-R.
           MOVE 2 TO RK.
           READ RLF INVALID KEY DISPLAY "R2-INVALID".
           DISPLAY "RLF2=" RLF-REC.
           CLOSE RLF.
           OPEN INPUT SQ.
           DISPLAY "OPEN-SQ=" ST-S.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ1=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ2=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ3=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF".
           CLOSE SQ.
           MOVE 1 TO RK.
           START RLF KEY IS EQUAL TO RK.
           STOP RUN.
      *>--- test
      *> id: g85_f20_04
      *> rules: [1985-GR-VIII.4.4.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.4.4 GR4 - "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements", and its Table 2 (Permissible
      *> Statements) gives, for each access mode, the open modes in
      *> which READ, WRITE, REWRITE, START and DELETE may be used.
      *> Every X cell exercised here succeeds, §1985:VIII.1.3.4 "The
      *> input-output statement is successfully executed and no further
      *> information is available" = 00; every blank cell exercised
      *> gets the status §1985:VIII.1.3.4 names for it:
      *>   "The execution of a READ or START statement is attempted on
      *>   a file not open in the input or I-O mode" = 47;
      *>   "The execution of a WRITE statement is attempted on a file
      *>   not open in the I-O, output, or extend mode" = 48;
      *>   "The execution of a DELETE or REWRITE statement is attempted
      *>   on a file not open in the I-O mode" = 49.
      *> Each REWRITE or DELETE refused in the input mode follows a
      *> successful READ (sequential access) or is keyed (dynamic
      *> access), so status 43 never also applies. The never-opened
      *> READ is the "successfully executed prior" leg (47). Lines:
      *>   R  sequential access: NOTOPEN READ 47; OUTPUT WRITE x3 00,
      *>      READ 47, START 47; INPUT READ, START, READ 00, WRITE 48,
      *>      REWRITE 49, DELETE 49; I-O READ, REWRITE, READ, DELETE,
      *>      START, READ 00; EXTEND WRITE 00, READ 47; read-back
      *>      NEW1 SEQ3 SEQ4 then at end 10 (SEQ2 deleted, SEQ1
      *>      rewritten, SEQ4 appended).
      *>   D  dynamic access: OUTPUT WRITE 00, READ 47, START 47; I-O
      *>      WRITE 00, random READ 00, START 00, READ NEXT 00; INPUT
      *>      WRITE 48, REWRITE 49, DELETE 49.
      *>   N  random access: OUTPUT WRITE 00, READ 47; I-O WRITE 00,
      *>      READ 00; INPUT READ 00, WRITE 48.
      *> An INVALID KEY imperative that ran on a 4x status would add an
      *> unexpected line: 4x is a logic error, not the invalid key
      *> condition. Continuing after a 4x status with no USE procedure
      *> is the implementor's choice (§1985:VIII.1.3.4); WiseOwl
      *> continues.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2004.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "g85f2004.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT D ASSIGN TO "g85f2004d.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS DK
               FILE STATUS IS ST-D.
           SELECT N ASSIGN TO "g85f2004n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS NK
               FILE STATUS IS ST-N.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(4).
       FD D.
       01 D-REC PIC X(4).
       FD N.
       01 N-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 DK PIC 9(4).
       01 NK PIC 9(4).
       01 ST-R PIC XX.
       01 ST-D PIC XX.
       01 ST-N PIC XX.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-NOTOPEN-READ=" ST-R
           OPEN OUTPUT R
           MOVE "SEQ1" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           MOVE ST-R TO S1
           MOVE "SEQ2" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           MOVE ST-R TO S2
           MOVE "SEQ3" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           DISPLAY "R-OUTPUT-WRITE=" S1 S2 ST-R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-OUTPUT-READ=" ST-R
           MOVE 1 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "R-SINV" END-START
           DISPLAY "R-OUTPUT-START=" ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-INPUT-READ=" ST-R " " R-REC
           MOVE 3 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "R-SINV" END-START
           DISPLAY "R-INPUT-START=" ST-R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-INPUT-READ=" ST-R " " R-REC
           MOVE "BAD9" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           DISPLAY "R-INPUT-WRITE=" ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           REWRITE R-REC
           DISPLAY "R-INPUT-REWRITE=" ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DELETE R RECORD
           DISPLAY "R-INPUT-DELETE=" ST-R
           CLOSE R
           OPEN I-O R
           READ R AT END DISPLAY "R-AT-END" END-READ
           MOVE ST-R TO S1
           MOVE "NEW1" TO R-REC
           REWRITE R-REC
           DISPLAY "R-IO-READ-REWRITE=" S1 ST-R
           READ R AT END DISPLAY "R-AT-END" END-READ
           MOVE ST-R TO S1
           DELETE R RECORD
           DISPLAY "R-IO-READ-DELETE=" S1 ST-R
           MOVE 3 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "R-SINV" END-START
           MOVE ST-R TO S1
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-IO-START-READ=" S1 ST-R " " R-REC
           CLOSE R
           OPEN EXTEND R
           MOVE "SEQ4" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           DISPLAY "R-EXTEND-WRITE=" ST-R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-EXTEND-READ=" ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R " " R-REC
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R " " R-REC
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R " " R-REC
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R
           CLOSE R
           OPEN OUTPUT D
           MOVE 2 TO DK
           MOVE "DYN2" TO D-REC
           WRITE D-REC INVALID KEY DISPLAY "D-WINV" END-WRITE
           DISPLAY "D-OUTPUT-WRITE=" ST-D
           READ D INVALID KEY DISPLAY "D-RINV" END-READ
           DISPLAY "D-OUTPUT-READ=" ST-D
           START D KEY IS EQUAL TO DK
               INVALID KEY DISPLAY "D-SINV" END-START
           DISPLAY "D-OUTPUT-START=" ST-D
           CLOSE D
           OPEN I-O D
           MOVE 5 TO DK
           MOVE "DYN5" TO D-REC
           WRITE D-REC INVALID KEY DISPLAY "D-WINV" END-WRITE
           DISPLAY "D-IO-WRITE=" ST-D
           MOVE 2 TO DK
           READ D INVALID KEY DISPLAY "D-RINV" END-READ
           DISPLAY "D-IO-READ=" ST-D " " D-REC
           MOVE 3 TO DK
           START D KEY IS NOT LESS THAN DK
               INVALID KEY DISPLAY "D-SINV" END-START
           DISPLAY "D-IO-START=" ST-D
           READ D NEXT RECORD AT END DISPLAY "D-AT-END" END-READ
           DISPLAY "D-IO-READNEXT=" ST-D " " D-REC
           CLOSE D
           OPEN INPUT D
           MOVE 7 TO DK
           MOVE "BAD7" TO D-REC
           WRITE D-REC INVALID KEY DISPLAY "D-WINV" END-WRITE
           DISPLAY "D-INPUT-WRITE=" ST-D
           MOVE 2 TO DK
           REWRITE D-REC INVALID KEY DISPLAY "D-RWINV" END-REWRITE
           DISPLAY "D-INPUT-REWRITE=" ST-D
           DELETE D RECORD INVALID KEY DISPLAY "D-DINV" END-DELETE
           DISPLAY "D-INPUT-DELETE=" ST-D
           CLOSE D
           OPEN OUTPUT N
           MOVE 1 TO NK
           MOVE "RAN1" TO N-REC
           WRITE N-REC INVALID KEY DISPLAY "N-WINV" END-WRITE
           DISPLAY "N-OUTPUT-WRITE=" ST-N
           READ N INVALID KEY DISPLAY "N-RINV" END-READ
           DISPLAY "N-OUTPUT-READ=" ST-N
           CLOSE N
           OPEN I-O N
           MOVE 3 TO NK
           MOVE "RAN3" TO N-REC
           WRITE N-REC INVALID KEY DISPLAY "N-WINV" END-WRITE
           DISPLAY "N-IO-WRITE=" ST-N
           MOVE 1 TO NK
           READ N INVALID KEY DISPLAY "N-RINV" END-READ
           DISPLAY "N-IO-READ=" ST-N " " N-REC
           CLOSE N
           OPEN INPUT N
           MOVE 3 TO NK
           READ N INVALID KEY DISPLAY "N-RINV" END-READ
           DISPLAY "N-INPUT-READ=" ST-N " " N-REC
           MOVE 4 TO NK
           WRITE N-REC INVALID KEY DISPLAY "N-WINV" END-WRITE
           DISPLAY "N-INPUT-WRITE=" ST-N
           CLOSE N
           EXIT PROGRAM.
       END PROGRAM G85F2004.
      *>--- test
      *> id: g85_f20_04-use-85
      *> rules: [1985-GR-VIII.4.4.4-4]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of the sequential-access leg R of g85_f20_04. §1985:VIII.4.4.4 GR4: "An OPEN statement
      *> must be successfully executed prior to the execution of any of the permissible input-output statements." Every X cell of its
      *> Table 2 exercised here succeeds with 00 (OUTPUT: WRITE; INPUT: READ, START; I-O: READ, REWRITE, DELETE, START; EXTEND:
      *> WRITE), as the read-back shows. The one critical status of the run, 47, is the READ of a file open in the extend mode (a
      *> blank cell, §1985:VIII.1.3.4 "attempted on a file not open in the input or I-O mode"), the last statement; the USE
      *> procedure of R displays it and ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the
      *> implementor).
      *> §1985:VIII.4.4.4 GR4 - "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements", and its Table 2 (Permissible
      *> Statements) gives, for each access mode, the open modes in
      *> which READ, WRITE, REWRITE, START and DELETE may be used.
      *> Every X cell exercised here succeeds, §1985:VIII.1.3.4 "The
      *> input-output statement is successfully executed and no further
      *> information is available" = 00; every blank cell exercised
      *> gets the status §1985:VIII.1.3.4 names for it:
      *>   "The execution of a READ or START statement is attempted on
      *>   a file not open in the input or I-O mode" = 47;
      *>   "The execution of a WRITE statement is attempted on a file
      *>   not open in the I-O, output, or extend mode" = 48;
      *>   "The execution of a DELETE or REWRITE statement is attempted
      *>   on a file not open in the I-O mode" = 49.
      *> Each REWRITE or DELETE refused in the input mode follows a
      *> successful READ (sequential access) or is keyed (dynamic
      *> access), so status 43 never also applies. The never-opened
      *> READ is the "successfully executed prior" leg (47). Lines:
      *>   R  sequential access: NOTOPEN READ 47; OUTPUT WRITE x3 00,
      *>      READ 47, START 47; INPUT READ, START, READ 00, WRITE 48,
      *>      REWRITE 49, DELETE 49; I-O READ, REWRITE, READ, DELETE,
      *>      START, READ 00; EXTEND WRITE 00, READ 47; read-back
      *>      NEW1 SEQ3 SEQ4 then at end 10 (SEQ2 deleted, SEQ1
      *>      rewritten, SEQ4 appended).
      *>   D  dynamic access: OUTPUT WRITE 00, READ 47, START 47; I-O
      *>      WRITE 00, random READ 00, START 00, READ NEXT 00; INPUT
      *>      WRITE 48, REWRITE 49, DELETE 49.
      *>   N  random access: OUTPUT WRITE 00, READ 47; I-O WRITE 00,
      *>      READ 00; INPUT READ 00, WRITE 48.
      *> An INVALID KEY imperative that ran on a 4x status would add an
      *> unexpected line: 4x is a logic error, not the invalid key
      *> condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2004U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "g85f2004.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT D ASSIGN TO "g85f2004d.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS DK
               FILE STATUS IS ST-D.
           SELECT N ASSIGN TO "g85f2004n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS NK
               FILE STATUS IS ST-N.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(4).
       FD D.
       01 D-REC PIC X(4).
       FD N.
       01 N-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 DK PIC 9(4).
       01 NK PIC 9(4).
       01 ST-R PIC XX.
       01 ST-D PIC XX.
       01 ST-N PIC XX.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON R.
       R-ERR-PARA.
           DISPLAY "R-EXTEND-READ=" ST-R
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT R
           MOVE "SEQ1" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           MOVE ST-R TO S1
           MOVE "SEQ2" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           MOVE ST-R TO S2
           MOVE "SEQ3" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           DISPLAY "R-OUTPUT-WRITE=" S1 S2 ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-INPUT-READ=" ST-R " " R-REC
           MOVE 3 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "R-SINV" END-START
           DISPLAY "R-INPUT-START=" ST-R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-INPUT-READ=" ST-R " " R-REC
           CLOSE R
           OPEN I-O R
           READ R AT END DISPLAY "R-AT-END" END-READ
           MOVE ST-R TO S1
           MOVE "NEW1" TO R-REC
           REWRITE R-REC
           DISPLAY "R-IO-READ-REWRITE=" S1 ST-R
           READ R AT END DISPLAY "R-AT-END" END-READ
           MOVE ST-R TO S1
           DELETE R RECORD
           DISPLAY "R-IO-READ-DELETE=" S1 ST-R
           MOVE 3 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "R-SINV" END-START
           MOVE ST-R TO S1
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-IO-START-READ=" S1 ST-R " " R-REC
           CLOSE R
           OPEN EXTEND R
           MOVE "SEQ4" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "R-WINV" END-WRITE
           DISPLAY "R-EXTEND-WRITE=" ST-R
           CLOSE R
           OPEN INPUT R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R " " R-REC
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R " " R-REC
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R " " R-REC
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "R-CHECK=" ST-R
           CLOSE R
           OPEN EXTEND R
           READ R AT END DISPLAY "R-AT-END" END-READ
           DISPLAY "NOT REACHED"
           STOP RUN.
