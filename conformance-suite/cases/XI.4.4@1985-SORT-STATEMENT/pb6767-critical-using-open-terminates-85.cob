      *>--- conformance-case
      *> id: pb6767-critical-using-open-terminates-85
      *> rules: [1985-GR-XI.4.4.4-9, 1985-GR-XI.4.1.4-7]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6767 - COBOL-85: the implicit OPEN of a SORT or MERGE USING file ends with a CRITICAL status.
      *> §1985:XI.4.4.4 GR9 and §1985:XI.4.1.4 GR7: for each USING file "The initiation is performed as if an OPEN
      *> statement with the INPUT phrase had been executed", and the implicit functions "are performed such that any
      *> associated USE AFTER EXCEPTION/ERROR procedures are executed" (GR9, quoted). A USING file that does not exist
      *> ends that OPEN with '35', a critical status (§1985:IX.1.3.4: "any that begin with the digit 3 or 4"), and
      *> "the implementor determines what action is taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:IX.1.3.4). The determination (docs/conformance/3/D-SORT-IMPLICIT-TRANSFERS.md (a),
      *> (e)): the SORT or MERGE is terminated, with or without a USE procedure, and the run unit goes on with the
      *> next statement (the file has a FILE STATUS clause). A terminated statement performs none of its remaining
      *> implicit functions, so the GIVING file is never opened and keeps the record the program seeded.
      *> Expected: the USE procedure runs once, for the failing OPEN, in the legs whose file has one (L2, L4); the
      *> status after the statement is the OPEN's '35' (no as-if CLOSE ran); OUT-G still holds "OLD" in every leg.
      *> A statement that went on after the failed OPEN would fail its as-if READ ('47') or write the GIVING file,
      *> and OUT-G would not hold "OLD" alone.
      *> Not a portable test (kb/Work PB6880): what the run unit does after a critical status is the implementor's
      *> (§1985:IX.1.3.4: "the implementor determines what action is taken after the execution of any applicable USE
      *> AFTER STANDARD EXCEPTION procedure"; §1985:C.2 item 43), so a conforming compiler may end the run at the failed
      *> OPEN and print none of these lines; the expectation is WiseOwl's determination, D-SORT-IMPLICIT-TRANSFERS (a), (e).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6767U85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRC-B ASSIGN TO "pb6767ub.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS SB-ST.
           SELECT MISS-N ASSIGN TO "pb6767u-never-written-n.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MN-ST.
           SELECT MISS-U ASSIGN TO "pb6767u-never-written-u.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MU-ST.
           SELECT OUT-G ASSIGN TO "pb6767ug.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS OG-ST.
           SELECT SRT-FILE ASSIGN TO "pb6767uw.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  SRC-B.
       01  SB-REC   PIC X(3).
       FD  MISS-N.
       01  MN-REC   PIC X(3).
       FD  MISS-U.
       01  MU-REC   PIC X(3).
       FD  OUT-G.
       01  OG-REC   PIC X(3).
       SD  SRT-FILE.
       01  SRT-REC  PIC X(3).
       WORKING-STORAGE SECTION.
       01  SB-ST    PIC XX.
       01  MN-ST    PIC XX.
       01  MU-ST    PIC XX.
       01  OG-ST    PIC XX.
       01  LEG      PIC XX.
       01  EOF-FLAG PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-MISS SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON MISS-U.
       D-MISS-P.
           DISPLAY LEG "-USE=" MU-ST.
       END DECLARATIVES.
       MAIN SECTION.
       SEED.
           OPEN OUTPUT SRC-B.
           MOVE "B" TO SB-REC.
           WRITE SB-REC.
           CLOSE SRC-B.
       LEG-1.
           MOVE "L1" TO LEG.
           PERFORM SEED-OUT.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING MISS-N GIVING OUT-G.
           DISPLAY "L1-AFTER=" MN-ST.
           PERFORM SHOW-OUT.
       LEG-2.
           MOVE "L2" TO LEG.
           PERFORM SEED-OUT.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               USING MISS-U GIVING OUT-G.
           DISPLAY "L2-AFTER=" MU-ST.
           PERFORM SHOW-OUT.
       LEG-3.
           MOVE "L3" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING MISS-N SRC-B GIVING OUT-G.
           DISPLAY "L3-AFTER=" MN-ST.
           PERFORM SHOW-OUT.
       LEG-4.
           MOVE "L4" TO LEG.
           PERFORM SEED-OUT.
           MERGE SRT-FILE ON ASCENDING KEY SRT-REC
               USING MISS-U SRC-B GIVING OUT-G.
           DISPLAY "L4-AFTER=" MU-ST.
           PERFORM SHOW-OUT.
           STOP RUN.
       UTIL SECTION.
       SEED-OUT.
           OPEN OUTPUT OUT-G.
           MOVE "OLD" TO OG-REC.
           WRITE OG-REC.
           CLOSE OUT-G.
       SHOW-OUT.
           MOVE "N" TO EOF-FLAG.
           OPEN INPUT OUT-G.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ OUT-G
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY LEG "-OUT=" OG-REC
               END-READ
           END-PERFORM.
           CLOSE OUT-G.
