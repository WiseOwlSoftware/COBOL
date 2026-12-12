      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-12-use-85
      *> rules: [1985-GR-VIII.4.5.4-12]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-VIII_4_5_4-12, its main program alone. §1985:VIII.4.5.4 GR12: "Following the
      *> unsuccessful execution of a READ statement, the content of the associated record area is undefined and the file position
      *> indicator is set to indicate that no valid next record has been established." The READ that finds the file at its end (10, its
      *> AT END phrase runs) is unsuccessful, so the READ after it finds no valid next record (GR4a, §1985:VIII.4.5.4 GR4: "no valid
      *> next record has been established, execution of the READ statement is unsuccessful"), status 46, the one critical status of
      *> the run, shown by the USE procedure, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to
      *> the implementor).
      *> §1985:VIII.4.5.4 GR12 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RD12U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-M ASSIGN TO "r85rd12m.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-M.
       01  RM-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RM-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-M.
       RM-ERR-1.
           DISPLAY "M-USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-1.
           OPEN OUTPUT REL-M.
           MOVE "AAAA" TO RM-REC.
           WRITE RM-REC.
           MOVE "BBBB" TO RM-REC.
           WRITE RM-REC.
           CLOSE REL-M.
           OPEN INPUT REL-M.
           READ REL-M RECORD AT END DISPLAY "M1 AT END".
           DISPLAY "M1 " FS " " RM-REC.
           READ REL-M RECORD AT END DISPLAY "M2 AT END".
           DISPLAY "M2 " FS " " RM-REC.
           READ REL-M RECORD AT END DISPLAY "M3 AT END " FS.
           MOVE "XX" TO FS.
           READ REL-M RECORD
               AT END DISPLAY "M4 AT END " FS
               NOT AT END DISPLAY "M4 NOT AT END " FS
           END-READ.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM R85RD12U.
      *>--- test
      *> id: g85_bf29_02-use-85
      *> rules: [1985-GR-VIII.4.5.4-13, 1985-GR-VIII.4.5.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of the RX legs of g85_bf29_02, with DK wide enough (PIC 99) for every record number, so
      *> the branch of GR10 that depends on the key item's size (N4 of the original) is not used. The READ NEXT of a dynamic file
      *> retrieves the next logical record (§1985:VIII.4.5.4 GR13); the file position indicator set by OPEN and START selects the
      *> first record whose number is not less than it, one set by a READ the first greater (GR4 c, d); the READ that finds no
      *> next record is at end 10; the READ after it finds no valid next record (GR4a, GR12): 46, the one critical status of the
      *> run, shown by the USE procedure of RX, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows
      *> it to the implementor).
      *
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2902U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WK
               FILE STATUS IS FS-W.
           SELECT RX ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS DK
               FILE STATUS IS FS-D.
           SELECT RE ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS EK
               FILE STATUS IS FS-E.
           SELECT OPTIONAL RO ASSIGN TO "g85bf2902n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS OK
               FILE STATUS IS FS-O.
       DATA DIVISION.
       FILE SECTION.
       FD  RW.
       01  WREC PIC X(5).
       FD  RX.
       01  DREC PIC X(5).
       FD  RE.
       01  EREC PIC X(5).
       FD  RO.
       01  OREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WK   PIC 99.
       01  DK   PIC 99.
       01  EK   PIC 99.
       01  OK   PIC 99.
       01  FS-W PIC XX.
       01  FS-D PIC XX.
       01  FS-E PIC XX.
       01  FS-O PIC XX.
       01  DK-E PIC Z9.
       01  EK-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RX.
       RX-ERR-PARA.
           DISPLAY "USE RX " FS-D.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT RW.
           MOVE 2 TO WK.
           MOVE "REC02" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W2 INVALID " FS-W.
           MOVE 5 TO WK.
           MOVE "REC05" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W5 INVALID " FS-W.
           MOVE 7 TO WK.
           MOVE "REC07" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W7 INVALID " FS-W.
           MOVE 12 TO WK.
           MOVE "REC12" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W12 INVALID " FS-W.
           CLOSE RW.
           OPEN INPUT RX.
           MOVE 2 TO DK.
           READ RX INVALID KEY
           DISPLAY "R1 INVALID " FS-D
               NOT INVALID KEY
               DISPLAY "R1 " DREC " " FS-D.
           READ RX NEXT AT END
           DISPLAY "N6 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N6 " DREC " " FS-D " " DK-E.
           CLOSE RX.
           OPEN INPUT RX.
           READ RX NEXT AT END
           DISPLAY "N1 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N1 " DREC " " FS-D " " DK-E.
           MOVE 5 TO DK.
           START RX KEY IS EQUAL TO DK
               INVALID KEY
               DISPLAY "ST INVALID " FS-D.
           READ RX NEXT AT END
           DISPLAY "N2 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N2 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N3 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N3 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N4 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N4 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N5 AT END " FS-D.
           READ RX NEXT AT END
           DISPLAY "N7 AT END " FS-D.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM G85B2902U.
      *>--- test
      *> id: g85_bf30_02
      *> rules: [1985-GR-VIII.4.5.4-14]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.4 GR14 - for a relative file with the RELATIVE
      *> KEY phrase, a format 1 READ "moves the relative record number
      *> of the record made available to the relative key data item
      *> according to the rules for the MOVE statement".
      *> The file holds records 2, 5 and 7 only (written by key,
      *> §1985:VIII.4.9.4 GR11b), so the stored numbers are not a
      *> count of reads.  The key item is clobbered (9999 / 99) before
      *> EVERY read, so each printed key can only come from the store
      *> GR14 requires; a missing store prints 9999 or 99.
      *> Leg D: dynamic access, READ NEXT (§1985:VIII.4.5.4 GR4c and
      *> GR4d select 2, then 5, then 7): KD must read 0002, 0005, 0007.
      *> Leg S: sequential access with RELATIVE KEY (the ACCESS MODE
      *> format's SEQUENTIAL [RELATIVE KEY IS data-name-1]) over the
      *> same physical file: KS is PIC 9(2), so the MOVE rules give
      *> 02, 05, 07 (a store of the raw 4-digit number would not fit).
      *> The fourth read of each leg is the at end condition: status 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT D ASSIGN TO "g85bf3002.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS KD
               FILE STATUS IS DS.
           SELECT S ASSIGN TO "g85bf3002.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS KS
               FILE STATUS IS SS.
       DATA DIVISION.
       FILE SECTION.
       FD D.
       01 D-REC PIC X(4).
       FD S.
       01 S-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 DS PIC XX.
       01 SS PIC XX.
       01 KD PIC 9(4).
       01 KS PIC 9(2).
       01  KD-E PIC ZZZ9.
       01  KS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT D.
           MOVE 5 TO KD.
           MOVE "R005" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "W5-IK".
           MOVE 2 TO KD.
           MOVE "R002" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "W2-IK".
           MOVE 7 TO KD.
           MOVE "R007" TO D-REC.
           WRITE D-REC INVALID KEY DISPLAY "W7-IK".
           CLOSE D.
           OPEN INPUT D.
           MOVE 9999 TO KD.
           READ D NEXT AT END DISPLAY "D1-ATEND".
           MOVE KD TO KD-E
           DISPLAY "D1=" DS " " KD-E " " D-REC.
           MOVE 9999 TO KD.
           READ D NEXT AT END DISPLAY "D2-ATEND".
           MOVE KD TO KD-E
           DISPLAY "D2=" DS " " KD-E " " D-REC.
           MOVE 9999 TO KD.
           READ D NEXT AT END DISPLAY "D3-ATEND".
           MOVE KD TO KD-E
           DISPLAY "D3=" DS " " KD-E " " D-REC.
           READ D NEXT AT END DISPLAY "D4-ATEND=" DS.
           CLOSE D.
           OPEN INPUT S.
           MOVE 99 TO KS.
           READ S AT END DISPLAY "S1-ATEND".
           MOVE KS TO KS-E
           DISPLAY "S1=" SS " " KS-E " " S-REC.
           MOVE 99 TO KS.
           READ S AT END DISPLAY "S2-ATEND".
           MOVE KS TO KS-E
           DISPLAY "S2=" SS " " KS-E " " S-REC.
           MOVE 99 TO KS.
           READ S AT END DISPLAY "S3-ATEND".
           MOVE KS TO KS-E
           DISPLAY "S3=" SS " " KS-E " " S-REC.
           READ S AT END DISPLAY "S4-ATEND=" SS.
           CLOSE S.
           EXIT PROGRAM.
       END PROGRAM G85BF3002.
      *>--- test
      *> id: w85_pb370_read_relative_invalid_key
      *> rules: [1985-GR-VIII.4.5.4-15]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb370_read_relative_invalid_key, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VIII.4.5.4 GR15 "For a relative file, execution
      *>     of a format 2 READ statement sets the file"
      *> ISO §2023:14.9.30.4 GR29: "For a relative file, execution of a READ
      *> statement sets the file position indicator to the value
      *> contained in the data item referenced by the RELATIVE KEY
      *> clause for the file, and the record whose relative record
      *> number equals the file position indicator is made available in
      *> the record area associated with file-name-1. If the physical
      *> file does not contain such a record, the invalid key condition
      *> exists and execution of the READ statement is unsuccessful.
      *> (See 9.1.14, Invalid key condition.)"
      *> §2023:9.1.14 (item 2): with INVALID KEY written, control goes to its
      *> imperative statement and no exception procedure runs; 3): with
      *> no INVALID KEY phrase, "any applicable exception processing
      *> statements are executed" - here the file's USE procedure.
      *> '23' is the §2023:9.1.13.5 GR3a value: "an attempt is made to
      *> randomly access a record that does not exist in the physical
      *> file". FR holds relative record numbers 2, 4 and 5.
      *>   R4   random READ of RRN 4: found, NOT INVALID KEY, REC-4.
      *>   N4   READ NEXT: the indicator was SET FROM RK (4), so the
      *>        next record is 5.
      *>   R2   random READ of RRN 2, then N2 READ NEXT -> 4. N4 had
      *>        left the file at its last record, so only an indicator
      *>        re-set from RK (2) by the random READ can deliver 4
      *>        here.
      *>   R3   RRN 3 was never written: INVALID KEY, '23'.
      *>   R9   RRN 9 is past the last record: INVALID KEY, '23'.
      *>   R0   RRN 0 numbers no record (relative records number from
      *>        1): INVALID KEY, '23'.
      *>   R7   RRN 7, no INVALID KEY phrase: 9.1.14 3) runs the USE
      *>        procedure for FR (USE-FR 23), then the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370RI85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "pb370ri.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 R-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 ST PIC XX.
       01  RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FR.
       D-FR-P.
           DISPLAY "USE-FR " ST.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT FR
           MOVE 2 TO RK MOVE "REC-2" TO R-REC WRITE R-REC
           MOVE 4 TO RK MOVE "REC-4" TO R-REC WRITE R-REC
           MOVE 5 TO RK MOVE "REC-5" TO R-REC WRITE R-REC
           CLOSE FR
           OPEN INPUT FR
           MOVE 4 TO RK
           READ FR
               INVALID KEY DISPLAY "R4 INVALID"
               NOT INVALID KEY DISPLAY "R4 FOUND"
           END-READ
           DISPLAY "R4 " ST " " R-REC
           READ FR NEXT AT END DISPLAY "N4 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "N4 " ST " " RK-E " " R-REC
           MOVE 2 TO RK
           READ FR
               INVALID KEY DISPLAY "R2 INVALID"
           END-READ
           DISPLAY "R2 " ST " " R-REC
           READ FR NEXT AT END DISPLAY "N2 AT END" END-READ
           MOVE RK TO RK-E
           DISPLAY "N2 " ST " " RK-E " " R-REC
           MOVE 3 TO RK
           READ FR
               INVALID KEY DISPLAY "R3 INVALID"
               NOT INVALID KEY DISPLAY "R3 FOUND"
           END-READ
           DISPLAY "R3 " ST
           MOVE 9 TO RK
           READ FR
               INVALID KEY DISPLAY "R9 INVALID"
               NOT INVALID KEY DISPLAY "R9 FOUND"
           END-READ
           DISPLAY "R9 " ST
           MOVE 0 TO RK
           READ FR
               INVALID KEY DISPLAY "R0 INVALID"
               NOT INVALID KEY DISPLAY "R0 FOUND"
           END-READ
           DISPLAY "R0 " ST
           MOVE 7 TO RK
           READ FR
           DISPLAY "R7 " ST
           CLOSE FR
           EXIT PROGRAM.
       END PROGRAM PB370RI85.
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-16
      *> rules: [1985-GR-VIII.4.5.4-16]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The run unit's status reading
      *> (wiseowl/status-reads/85.json) is `continues`: the program
      *> goes on past a critical I-O status (39 on reldata.txt), and
      *> its expected lines hold only where the run unit does. "Certain
      *> classes of I-O status values indicate critical error
      *> conditions" and "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:VII.1.3.5; §1985:C.2 item 43), so
      *> no portable program observes those lines. The test stays out
      *> of the portable suite and WiseOwl alone runs it.
      *> Each WRITE carries INVALID KEY: the file has no USE AFTER
      *> STANDARD EXCEPTION procedure, so §1985:VIII.4.9.3 SR3
      *> requires the phrase (kb/Work PB5076).
      *> §1985:VIII.4.5.4 GR16 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLCONF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LONG-FILE ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT-W.
           SELECT SHORT-FILE ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT-R.
       DATA DIVISION.
       FILE SECTION.
       FD  LONG-FILE.
       01  LONG-REC         PIC X(20).
       FD  SHORT-FILE.
       01  SHORT-REC        PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT-W        PIC XX.
       01  WS-STAT-R        PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LONG-FILE.
           MOVE "ABCDEFGHIJKLMNOPQRST" TO LONG-REC.
           WRITE LONG-REC
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE LONG-FILE.
           DISPLAY "WRITTEN " WS-STAT-W.
           OPEN INPUT SHORT-FILE.
           DISPLAY "OPEN " WS-STAT-R.
           EXIT PROGRAM.
       END PROGRAM RLCONF.
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-17
      *> rules: [1985-GR-VIII.4.5.4-17]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.4 GR17 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "A" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END DISPLAY "EOF 1" END-READ
           DISPLAY "AFTER 1 " REL-REC.
           READ REL-FILE AT END DISPLAY "EOF 2" END-READ
           DISPLAY "AFTER 2".
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RDEND.
      *>--- test
      *> id: pb336_optional_absent_read_46_85-use-85
      *> rules: [1985-GR-VIII.4.5.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of the relative leg (3) of pb336_optional_absent_read_46_85. §1985:VIII.4.5.4 GR3: "The
      *> execution of the READ statement causes the value of the I-O status associated with file-name-1 to be updated." The OPEN of
      *> the absent OPTIONAL file RLA answers 05, the first READ NEXT 10 (its AT END phrase runs, no USE procedure), and the READ
      *> after it 46, the one critical status of the run, shown by the USE procedure of RLA, which ends the run unit with STOP RUN
      *> (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> ISO 14.9.30.4 GR21 first sentence -- "For a sequential READ statement, if the
      *> previous READ or START statement for the file connector was unsuccessful, then
      *> the READ statement is unsuccessful and the I-O status is set to '46'" -- against
      *> 9.1.13.4 item 1 c), which scopes '10' to a sequential READ "attempted FOR THE
      *> FIRST TIME on a file described as optional and the physical file is not present".
      *> The '10' arm is itself an unsuccessful READ, so GR21 governs every READ after it.
      *> kb/Work PB336. This is the 1985 twin of tests/conformance/2023/pb336_optional_
      *> absent_read_46.cob: the rule is version-invariant (no edition marker on 14.9.30.4
      *> GR21, on 9.1.13.4 or on 9.1.13.5, and Annex E lists no change to any of them), and
      *> the runtime connectors carry no edition gating, so the OLDEST supported edition is
      *> where a regression would show first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB33685U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL SQA ASSIGN TO "pb33685a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT SQP ASSIGN TO "pb33685p.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS PS.
           SELECT OPTIONAL RLA ASSIGN TO "pb33685r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS RS.
           SELECT OPTIONAL IXA ASSIGN TO "pb33685x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK
               FILE STATUS IS XS.
       DATA DIVISION.
       FILE SECTION.
       FD SQA.
       01 SQA-REC PIC X(10).
       FD SQP.
       01 SQP-REC PIC X(10).
       FD RLA.
       01 RLA-REC PIC X(10).
       FD IXA.
       01 IXA-REC.
          05 XK PIC X(4).
          05 FILLER PIC X(6).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 PS PIC XX.
       01 RS PIC XX.
       01 XS PIC XX.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       RLA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RLA.
       RLA-ERR-PARA.
           DISPLAY "REL-ABSENT R2=" RS
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT RLA
           DISPLAY "REL-ABSENT OPEN=" RS
           READ RLA NEXT AT END CONTINUE END-READ
           DISPLAY "REL-ABSENT R1=" RS
           READ RLA NEXT AT END CONTINUE END-READ
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM PB33685U.
