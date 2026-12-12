      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VIII_4_4_4-19-use-85
      *> rules: [1985-GR-VIII.4.4.4-19]
      *> accept: [85]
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
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-ABSENT.
           DISPLAY "STATUS BEFORE " A-STATUS.
           OPEN INPUT RA-FILE.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM W85C8U.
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
