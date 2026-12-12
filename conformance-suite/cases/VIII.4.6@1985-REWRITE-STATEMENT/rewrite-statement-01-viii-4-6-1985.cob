      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_4_6_2
      *> rules: [1985-FMT-VIII.4.6.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.6.2 (THE REWRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELDATA
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-NEW PIC X(10) VALUE "NEWVALUE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "OLDVALUE" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 1 TO WS-KEY.
           REWRITE REL-REC FROM WS-NEW
               INVALID KEY DISPLAY "REWRITE 1 INVALID"
               NOT INVALID KEY DISPLAY "REWRITE 1 OK"
           END-REWRITE.
           MOVE 5 TO WS-KEY.
           REWRITE REL-REC FROM WS-NEW
               INVALID KEY DISPLAY "REWRITE 5 INVALID"
               NOT INVALID KEY DISPLAY "REWRITE 5 OK"
           END-REWRITE.
           MOVE 1 TO WS-KEY.
           READ REL-FILE INVALID KEY DISPLAY "READ FAILED".
           DISPLAY REL-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RWTEST.
      *>--- test
      *> id: l1c26_rewrite_relative_invalid_key-use-85
      *> rules: [1985-GR-VIII.4.6.4-10, 1985-GR-VIII.4.6.4-12]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of l1c26_rewrite_relative_invalid_key, the size below the minimum. §1985:VIII.4.6.4 GR10: control after the
      *> REWRITE depends on the INVALID KEY and NOT INVALID KEY phrases (C1-C4: the invalid key condition 23 with its phrase runs
      *> no USE procedure, without one it does; a success runs the NOT INVALID KEY arm). GR12: a record size outside the RECORD IS
      *> VARYING limits makes the REWRITE unsuccessful, the record area unchanged: C5 (LN 3 against the minimum 5), the one critical status of the run (44),
      *> neither arm taken, shown by the USE procedure, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what
      *> follows it to the implementor).
      *> Setup: slot 1 = 'AAAAAAAAAA' (10), slot 2 = 'BBBBBBBBBB' (10); slots 7 and 9 are empty. RECORD IS VARYING 5 TO 20.
      *> DECL counts the runs of the USE procedure. Derivation of every expected line (1985):
      *>  C1 RK=7 (empty), both phrases: §1985:VIII.4.6.4 GR13 "If the file does not contain the record specified by the key,
      *>     the invalid key condition exists", status 23, the INVALID KEY arm runs (GR10), no USE procedure
      *>     (§1985:VIII.4.8.4 GR5: unless an INVALID KEY phrase takes precedence); the record area is unaffected.
      *>  C2 RK=1 (present), LN=12, both phrases: the record is replaced (level 2 allows another size, §1985:VIII.4.6.4 GR3),
      *>     00, the NOT INVALID KEY arm; C2R reads the 12-character record back, C2S the untouched slot 2.
      *>  C3 RK=9 (empty), only NOT INVALID KEY: 23 with no INVALID KEY phrase, so the USE procedure runs (DECL 0 to 1)
      *>     and no arm is taken.
      *>  C4 RK=2 (present), only INVALID KEY: 00, the phrase is ignored, no USE procedure.
      *>  The last REWRITE: the record size is outside the VARYING limits, §1985:VIII.4.6.4 GR12 "the execution of the
      *>     REWRITE statement is unsuccessful, the updating operation does not take place": status 44, neither arm taken,
      *>     the USE procedure runs (DECL 1 to 2) and shows the record area unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C26AU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "L1C26A.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON LN.
       01  RELF-REC                  PIC X(20).
       WORKING-STORAGE SECTION.
       01  RK                      PIC 9(4).
       01  LN                      PIC 9(4).
       01  ST                      PIC XX.
       01  DECL-CNT                PIC 9 VALUE 0.
       01  ARM                     PIC X(11).
       01  DECL-CNT-E PIC X.
       01  LN-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RELF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RELF.
       RELF-ERR-P.
           ADD 1 TO DECL-CNT.
           IF ST = "44"
               MOVE DECL-CNT TO DECL-CNT-E
               DISPLAY "USE ST=" ST " DECL=" DECL-CNT-E
                   " REC=" RELF-REC(1:3) " ARM=" ARM
               EXIT PROGRAM
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-1.
           OPEN OUTPUT RELF
           MOVE 1 TO RK
           MOVE 10 TO LN
           MOVE "AAAAAAAAAA" TO RELF-REC
           WRITE RELF-REC
           MOVE 2 TO RK
           MOVE 10 TO LN
           MOVE "BBBBBBBBBB" TO RELF-REC
           WRITE RELF-REC
           CLOSE RELF
           OPEN I-O RELF
      *> C1: absent slot, both phrases
           MOVE "NONE" TO ARM
           MOVE 7 TO RK
           MOVE 10 TO LN
           MOVE "XXXXXXXXXX" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C1 ST=" ST " DECL=" DECL-CNT-E
               " REC=" RELF-REC(1:10) " ARM=" ARM
      *> C2: present slot, both phrases
           MOVE "NONE" TO ARM
           MOVE 1 TO RK
           MOVE 12 TO LN
           MOVE "CCCCCCCCCCCC" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C2 ST=" ST " DECL=" DECL-CNT-E " ARM=" ARM
           MOVE SPACES TO RELF-REC
           MOVE 1 TO RK
           READ RELF
           MOVE LN TO LN-E
           DISPLAY "C2R ST=" ST " LN=" LN-E " REC=" RELF-REC(1:LN)
           MOVE SPACES TO RELF-REC
           MOVE 2 TO RK
           READ RELF
           MOVE LN TO LN-E
           DISPLAY "C2S ST=" ST " LN=" LN-E " REC=" RELF-REC(1:LN)
      *> C3: absent slot, NOT INVALID KEY only
           MOVE "NONE" TO ARM
           MOVE 9 TO RK
           MOVE 10 TO LN
           MOVE "YYYYYYYYYY" TO RELF-REC
           REWRITE RELF-REC
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C3 ST=" ST " DECL=" DECL-CNT-E " ARM=" ARM
      *> C4: present slot, INVALID KEY only
           MOVE "NONE" TO ARM
           MOVE 2 TO RK
           MOVE 10 TO LN
           MOVE "DDDDDDDDDD" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
           END-REWRITE
           MOVE DECL-CNT TO DECL-CNT-E
           DISPLAY "C4 ST=" ST " DECL=" DECL-CNT-E " ARM=" ARM
      *> C5: record size below the VARYING minimum
           MOVE "NONE" TO ARM
           MOVE 1 TO RK
           MOVE 3 TO LN
           MOVE "ZZZ" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM L1C26AU.
