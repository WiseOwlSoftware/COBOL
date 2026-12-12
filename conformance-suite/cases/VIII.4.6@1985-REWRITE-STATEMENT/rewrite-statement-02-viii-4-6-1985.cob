      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c26_rewrite_relative_invalid_key-use2-85
      *> rules: [1985-GR-VIII.4.6.4-10, 1985-GR-VIII.4.6.4-12]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of l1c26_rewrite_relative_invalid_key, the size above the maximum. §1985:VIII.4.6.4 GR10: control after the
      *> REWRITE depends on the INVALID KEY and NOT INVALID KEY phrases (C1-C4: the invalid key condition 23 with its phrase runs
      *> no USE procedure, without one it does; a success runs the NOT INVALID KEY arm). GR12: a record size outside the RECORD IS
      *> VARYING limits makes the REWRITE unsuccessful, the record area unchanged: C6 (LN 21 against the maximum 20), the one critical status of the run (44),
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
       PROGRAM-ID. L1C26AV.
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
                   " REC=" RELF-REC " ARM=" ARM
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
      *> C6: record size above the VARYING maximum
           MOVE "NONE" TO ARM
           MOVE 1 TO RK
           MOVE 21 TO LN
           MOVE ALL "W" TO RELF-REC
           REWRITE RELF-REC
               INVALID KEY MOVE "INVALID" TO ARM
               NOT INVALID KEY MOVE "NOT-INVALID" TO ARM
           END-REWRITE
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM L1C26AV.
      *>--- test
      *> id: g85_bf26_03-use-85
      *> rules: [1985-GR-VIII.4.6.4-13, 1985-GR-VIII.4.6.4-8]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of g85_bf26_03: its one critical status (49, the last I-O statement, a REWRITE with the
      *> file open INPUT) is displayed by the USE procedure, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what
      *> follows it to the implementor).
      *> §1985:VIII.4.6.4 GR13 - in the random access mode REWRITE
      *> replaces the record the relative key names, with no READ
      *> before it (RD1 shows UNO-01, RD2 shows TWO-02 untouched); for
      *> an absent record the invalid key condition exists (RW5 INV
      *> 23), the update does not take place (RD5 INV 23) and the
      *> record area is unaffected (AREA CINCO5).
      *> §1985:VIII.4.6.4 GR8 - every REWRITE updates the I-O status:
      *> 99 planted before each leg becomes 00 (RW1), 23 (RW5) and,
      *> with the file open INPUT, 49 (§1985:VIII.1.3.4, I-O Status =
      *> 49),
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2603U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "bf2603.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REL-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-FILE.
       REL-ERR-1.
           DISPLAY "USE " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "ONE-01" TO REL-REC.
           WRITE REL-REC.
           MOVE 2 TO WS-KEY.
           MOVE "TWO-02" TO REL-REC.
           WRITE REL-REC.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "UNO-01" TO REL-REC.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC
               INVALID KEY DISPLAY "RW1 INV " WS-STAT
               NOT INVALID KEY DISPLAY "RW1 OK " WS-STAT
           END-REWRITE.
           MOVE 5 TO WS-KEY.
           MOVE "CINCO5" TO REL-REC.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC
               INVALID KEY DISPLAY "RW5 INV " WS-STAT
               NOT INVALID KEY DISPLAY "RW5 OK " WS-STAT
           END-REWRITE.
           DISPLAY "AREA " REL-REC.
           READ REL-FILE INVALID KEY DISPLAY "RD5 INV " WS-STAT.
           MOVE 1 TO WS-KEY.
           READ REL-FILE INVALID KEY DISPLAY "RD1 INV " WS-STAT.
           DISPLAY "RD1 " REL-REC.
           MOVE 2 TO WS-KEY.
           READ REL-FILE INVALID KEY DISPLAY "RD2 INV " WS-STAT.
           DISPLAY "RD2 " REL-REC.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC.
           DISPLAY "NOT REACHED".
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85B2603U.
      *>--- test
      *> id: g85_f24_03
      *> rules: [1985-GR-VIII.4.6.4-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.6.4 GR2 - in sequential access, a REWRITE that
      *> follows a successful READ replaces the record that READ
      *> accessed. Record 2 is rewritten after the second READ and
      *> record 3 after the third; rereading the file shows records
      *> 2 and 3 replaced and record 1 untouched. Replacing the wrong
      *> record (the first, or the next) changes the reread lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2403.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO G85F2403
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "REC1-OLD" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           MOVE "REC2-OLD" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           MOVE "REC3-OLD" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           READ REL-FILE AT END DISPLAY "EOF1".
           READ REL-FILE AT END DISPLAY "EOF2".
           MOVE "REC2-NEW" TO REL-REC.
           REWRITE REL-REC.
           READ REL-FILE AT END DISPLAY "EOF3".
           MOVE "REC3-NEW" TO REL-REC.
           REWRITE REL-REC.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END DISPLAY "EOF4".
           DISPLAY REL-REC.
           READ REL-FILE AT END DISPLAY "EOF5".
           DISPLAY REL-REC.
           READ REL-FILE AT END DISPLAY "EOF6".
           DISPLAY REL-REC.
           READ REL-FILE AT END DISPLAY "EOF7".
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2403.
      *>--- test
      *> id: g85_bf07_08
      *> rules: [1985-GR-VIII.4.6.4-4]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.6.4 GR4 (Relative I-O REWRITE) - "The logical
      *> record released by a successful execution of the REWRITE
      *> statement is no longer available in the record area unless the
      *> file-name associated with record-name-1 is specified in a SAME
      *> RECORD AREA clause. The logical record is also available to
      *> the program as a record of other files referenced in the same
      *> SAME RECORD AREA clause as the associated I-O file, as well as
      *> the file associated with record-name-1."
      *> RA (relative, random access, open I-O) and RB (relative) share a
      *> SAME RECORD AREA. RA's record 2 holds OLDVAL02; with RK-A = 2,
      *> REWRITE RA-REC after MOVE "NEWVAL02" (random access needs no
      *> prior READ).
      *> ST  - the REWRITE succeeds: status 00.
      *> RWA - RA-REC still holds NEWVAL02.
      *> RWB - RB's record (two 4-character fields) holds NEWV/AL02.
      *> FIL - RA's record 2 read back: NEWVAL02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0708.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "BF0708RA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK-A
               FILE STATUS IS ST-A.
           SELECT RB ASSIGN TO "BF0708RB"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK-B.
       I-O-CONTROL.
           SAME RECORD AREA FOR RA RB.
       DATA DIVISION.
       FILE SECTION.
       FD  RA.
       01  RA-REC PIC X(8).
       FD  RB.
       01  RB-REC.
           05  RB-1 PIC X(4).
           05  RB-2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK-A PIC 9.
       01  RK-B PIC 9.
       01  ST-A PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RA.
           MOVE 2 TO RK-A.
           MOVE "OLDVAL02" TO RA-REC.
           WRITE RA-REC INVALID KEY DISPLAY "W INVALID".
           CLOSE RA.
           OPEN I-O RA.
           OPEN OUTPUT RB.
           MOVE 2 TO RK-A.
           MOVE "NEWVAL02" TO RA-REC.
           REWRITE RA-REC INVALID KEY DISPLAY "RW INVALID".
           DISPLAY "ST=" ST-A.
           DISPLAY "RWA=" RA-REC.
           DISPLAY "RWB=" RB-1 "/" RB-2.
           CLOSE RA RB.
           OPEN INPUT RA.
           MOVE 2 TO RK-A.
           READ RA INVALID KEY DISPLAY "R INVALID".
           DISPLAY "FIL=" RA-REC.
           CLOSE RA.
           EXIT PROGRAM.
       END PROGRAM G85BF0708.
      *>--- test
      *> id: 1985-GR-VIII_4_6_4-5
      *> rules: [1985-GR-VIII.4.6.4-5]
      *> accept: [85]
      *>---
      *> Each WRITE carries INVALID KEY: the file has no USE AFTER
      *> STANDARD EXCEPTION procedure, so §1985:VIII.4.9.3 SR3
      *> requires the phrase (kb/Work PB5076).
      *> §1985:VIII.4.6.4 GR5 (THE REWRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RW05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-F ASSIGN TO "r85rw05.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-F.
       01  RL-REC PIC X(6).
       01  RL-NUM PIC 9(6).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  WS-SHORT PIC X(3) VALUE "ABC".
       01  WS-LONG PIC X(10) VALUE "LONGERTHAN".
       01  WS-N3 PIC 9(3) VALUE 123.
       01  WS-N3-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-1.
           OPEN OUTPUT REL-F.
           MOVE "111111" TO RL-REC.
           WRITE RL-REC
               INVALID KEY DISPLAY "INVALID KEY".
           MOVE "222222" TO RL-REC.
           WRITE RL-REC
               INVALID KEY DISPLAY "INVALID KEY".
           MOVE "333333" TO RL-REC.
           WRITE RL-REC
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE REL-F.
           OPEN I-O REL-F.
           READ REL-F RECORD AT END DISPLAY "U1 AT END".
           MOVE "XX" TO FS.
           REWRITE RL-REC FROM WS-SHORT.
           DISPLAY "U1 " FS " [" WS-SHORT "]".
           READ REL-F RECORD AT END DISPLAY "U2 AT END".
           MOVE "XX" TO FS.
           REWRITE RL-REC FROM WS-LONG.
           DISPLAY "U2 " FS " [" WS-LONG "]".
           READ REL-F RECORD AT END DISPLAY "U3 AT END".
           MOVE "XX" TO FS.
           REWRITE RL-NUM FROM WS-N3.
           MOVE WS-N3 TO WS-N3-E
           DISPLAY "U3 " FS " [" WS-N3-E "]".
           CLOSE REL-F.
           OPEN INPUT REL-F.
           READ REL-F RECORD AT END DISPLAY "V1 AT END".
           DISPLAY "V1 [" RL-REC "]".
           READ REL-F RECORD AT END DISPLAY "V2 AT END".
           DISPLAY "V2 [" RL-REC "]".
           READ REL-F RECORD AT END DISPLAY "V3 AT END".
           DISPLAY "V3 [" RL-REC "]".
           READ REL-F RECORD AT END DISPLAY "V4 AT END".
           CLOSE REL-F.
           EXIT PROGRAM.
       END PROGRAM R85RW05.
      *>--- test
      *> id: 1985-GR-VIII_4_6_4-6
      *> rules: [1985-GR-VIII.4.6.4-6]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.6.4 GR6 (THE REWRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWRT6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC              PIC X(7).
       WORKING-STORAGE SECTION.
       01  WS-REC               PIC X(7).
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT REL-FILE.
           MOVE "ORIGINL" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           READ REL-FILE
               AT END DISPLAY "NO RECORD".
           MOVE "UPDATED" TO WS-REC.
           REWRITE REL-REC FROM WS-REC.
           DISPLAY WS-REC.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE
               AT END DISPLAY "NO RECORD".
           DISPLAY REL-REC.
           DISPLAY WS-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RWRT6.
