      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VIII_1_3_1-p1-use-85
      *> rules: [1985-GR-VIII.1.2-p1, 1985-GR-VIII.1.2-p2, 1985-GR-VIII.1.3.1-p1, 1985-GR-VIII.1.3.1-p2, 1985-GR-VIII.1.3.3-p1, 1985-GR-VIII.1.3.4-p1, 1985-GR-VIII.1.3.4-p2, 1985-GR-VIII.1.3.4-p5, 1985-GR-VIII.1.3.5-p1, 1985-GR-VIII.1.3.5-p3, 1985-GR-VIII.1.3.6-p1, 1985-GR-VIII.2.4.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-VIII_1_3_1-p1: every observation is made before the
      *> one critical status of the run, a READ NEXT after the at end condition (status 46), whose USE
      *> procedure displays the status and ends the run unit with STOP RUN, so §1985:VIII.1.3.4 p3
      *> ("the implementor determines what action is taken after the execution of any applicable USE
      *> AFTER STANDARD EXCEPTION procedure") has nothing to decide.
      *> The tenth record is the one addressed by relative record number 10 (§1985:VIII.1.3.1 p2);
      *> an invalid key condition leaves the file unaffected (§1985:VIII.1.3.5 p1) and, with an
      *> INVALID KEY phrase, runs no USE procedure (§1985:VIII.1.3.5 p3); the at end condition
      *> comes from READ (§1985:VIII.1.3.6 p1); the file position indicator is set by START and READ
      *> (§1985:VIII.1.3.3 p1); the I-O status is set before any USE procedure runs (§1985:VIII.1.3.4 p1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCONU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "S13RELCONU.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
           SELECT OPTIONAL OFILE ASSIGN TO "S13NOSUCHRELU.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-OSTAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       FD  OFILE
           LABEL RECORDS ARE STANDARD.
       01  OREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY   PIC 9(4).
       01  WS-STAT  PIC XX.
       01  WS-OSTAT PIC XX.
       01  WS-USE   PIC 9 VALUE 0.
       01  WS-OUSE  PIC 9 VALUE 0.
       01  WS-USE-E PIC X.
       01  WS-KEY-E PIC ZZZ9.
       01  WS-OUSE-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RFILE.
       R-PARA.
           ADD 1 TO WS-USE.
           DISPLAY "USE RFILE STATUS " WS-STAT.
           IF WS-STAT = "46" EXIT PROGRAM.
       O-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OFILE.
       O-PARA.
           ADD 1 TO WS-OUSE.
           DISPLAY "USE OFILE STATUS " WS-OSTAT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE 10 TO WS-KEY. MOVE "TEN" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BAD W10".
           MOVE 3 TO WS-KEY. MOVE "THREE" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BAD W3".
           CLOSE RFILE.
           OPEN I-O RFILE.
           MOVE 10 TO WS-KEY. MOVE SPACES TO RREC.
           READ RFILE INVALID KEY DISPLAY "WRONG IK R10"
               NOT INVALID KEY DISPLAY "R10 NOT-IK " RREC " " WS-STAT
           END-READ.
           MOVE 5 TO WS-KEY. MOVE "KEEP" TO RREC.
           READ RFILE INVALID KEY DISPLAY "R5 IK " WS-STAT " " RREC
               NOT INVALID KEY DISPLAY "WRONG NOT-IK R5"
           END-READ.
           MOVE 10 TO WS-KEY. MOVE "DUP" TO RREC.
           WRITE RREC NOT INVALID KEY DISPLAY "WRONG NOT-IK W10"
           END-WRITE.
           MOVE WS-USE TO WS-USE-E
           DISPLAY "AFTER DUP WRITE " WS-STAT " USE=" WS-USE-E.
           MOVE 5 TO WS-KEY. MOVE "FIVE" TO RREC.
           REWRITE RREC INVALID KEY DISPLAY "RW5 IK " WS-STAT.
           DELETE RFILE INVALID KEY DISPLAY "DEL5 IK " WS-STAT.
           MOVE 99 TO WS-KEY.
           START RFILE KEY IS GREATER THAN WS-KEY
               INVALID KEY DISPLAY "START99 IK " WS-STAT.
           MOVE 10 TO WS-KEY.
           READ RFILE INVALID KEY DISPLAY "BAD".
           DISPLAY "R10 UNAFFECTED " RREC.
           MOVE 1 TO WS-KEY.
           START RFILE KEY IS NOT LESS THAN WS-KEY
               INVALID KEY DISPLAY "BAD START".
           READ RFILE NEXT AT END DISPLAY "BAD END".
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "NEXT1 " RREC " KEY " WS-KEY-E.
           MOVE 7 TO WS-KEY. MOVE "SEVEN" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BAD W7".
           MOVE 10 TO WS-KEY. MOVE "TEN-B" TO RREC.
           REWRITE RREC INVALID KEY DISPLAY "BAD RW10".
           READ RFILE NEXT AT END DISPLAY "BAD END2".
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "NEXT2 " RREC " KEY " WS-KEY-E.
           READ RFILE NEXT AT END DISPLAY "NEXT3 AT END " WS-STAT.
           READ RFILE NEXT AT END DISPLAY "NEXT3 AT END " WS-STAT.
           MOVE WS-USE TO WS-USE-E
           DISPLAY "USE COUNT AFTER SUCCESSES " WS-USE-E.
           OPEN INPUT OFILE.
           MOVE WS-OUSE TO WS-OUSE-E
           DISPLAY "OPTIONAL OPEN " WS-OSTAT " OUSE=" WS-OUSE-E.
           CLOSE OFILE.
           READ RFILE NEXT AT END DISPLAY "NEXT4 AT END " WS-STAT.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM RELCONU.
      *>--- test
      *> id: 1985-GR-VIII_1_3_1-p1
      *> rules: [1985-GR-VIII.1.3.1-p1, 1985-GR-VIII.1.3.1-p2, 1985-GR-VIII.1.3.3-p1, 1985-GR-VIII.1.3.4-p1, 1985-GR-VIII.1.3.4-p2, 1985-GR-VIII.1.3.4-p5, 1985-GR-VIII.1.3.5-3, 1985-GR-VIII.1.3.5-p1, 1985-GR-VIII.1.3.5-p3, 1985-GR-VIII.1.3.6-p1, 1985-GR-VIII.2.4.1-p1, 1985-GR-VIII.1.2-p1, 1985-GR-VIII.1.2-p2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.1.3.1 p1; §1985:VIII.1.3.1 p2; §1985:VIII.1.3.3 p1;
      *> §1985:VIII.1.3.4 p1; §1985:VIII.1.3.4 p2; §1985:VIII.1.3.4 p5;
      *> §1985:VIII.1.3.5 GR3; §1985:VIII.1.3.5 p1; §1985:VIII.1.3.5 p3;
      *> §1985:VIII.1.3.6 p1; §1985:VIII.2.4.1 p1; §1985:VIII.1.2 p1;
      *> §1985:VIII.1.2 p2 (LANGUAGE CONCEPTS.). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-13.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-13 probe: 1985 Relative I-O language concepts (VIII.1.1,
      * VIII.1.3.1, VIII.1.3.3-VIII.1.3.6) at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCON.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "S13RELCON.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
           SELECT OPTIONAL OFILE ASSIGN TO "S13NOSUCHREL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-OSTAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       FD  OFILE
           LABEL RECORDS ARE STANDARD.
       01  OREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY   PIC 9(4).
       01  WS-STAT  PIC XX.
       01  WS-OSTAT PIC XX.
       01  WS-USE   PIC 9 VALUE 0.
       01  WS-OUSE  PIC 9 VALUE 0.
       01  WS-USE-E PIC X.
       01  WS-KEY-E PIC ZZZ9.
       01  WS-OUSE-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RFILE.
       R-PARA.
           ADD 1 TO WS-USE.
           DISPLAY "USE RFILE STATUS " WS-STAT.
       O-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON OFILE.
       O-PARA.
           ADD 1 TO WS-OUSE.
           DISPLAY "USE OFILE STATUS " WS-OSTAT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE 10 TO WS-KEY. MOVE "TEN" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BAD W10".
           MOVE 3 TO WS-KEY. MOVE "THREE" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BAD W3".
           CLOSE RFILE.
           OPEN I-O RFILE.
           MOVE 10 TO WS-KEY. MOVE SPACES TO RREC.
           READ RFILE INVALID KEY DISPLAY "WRONG IK R10"
               NOT INVALID KEY DISPLAY "R10 NOT-IK " RREC " " WS-STAT
           END-READ.
           MOVE 5 TO WS-KEY. MOVE "KEEP" TO RREC.
           READ RFILE INVALID KEY DISPLAY "R5 IK " WS-STAT " " RREC
               NOT INVALID KEY DISPLAY "WRONG NOT-IK R5"
           END-READ.
           MOVE 10 TO WS-KEY. MOVE "DUP" TO RREC.
           WRITE RREC NOT INVALID KEY DISPLAY "WRONG NOT-IK W10"
           END-WRITE.
           MOVE WS-USE TO WS-USE-E
           DISPLAY "AFTER DUP WRITE " WS-STAT " USE=" WS-USE-E.
           MOVE 5 TO WS-KEY. MOVE "FIVE" TO RREC.
           REWRITE RREC INVALID KEY DISPLAY "RW5 IK " WS-STAT.
           DELETE RFILE INVALID KEY DISPLAY "DEL5 IK " WS-STAT.
           MOVE 99 TO WS-KEY.
           START RFILE KEY IS GREATER THAN WS-KEY
               INVALID KEY DISPLAY "START99 IK " WS-STAT.
           MOVE 10 TO WS-KEY.
           READ RFILE INVALID KEY DISPLAY "BAD".
           DISPLAY "R10 UNAFFECTED " RREC.
           MOVE 1 TO WS-KEY.
           START RFILE KEY IS NOT LESS THAN WS-KEY
               INVALID KEY DISPLAY "BAD START".
           READ RFILE NEXT AT END DISPLAY "BAD END".
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "NEXT1 " RREC " KEY " WS-KEY-E.
           MOVE 7 TO WS-KEY. MOVE "SEVEN" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BAD W7".
           MOVE 10 TO WS-KEY. MOVE "TEN-B" TO RREC.
           REWRITE RREC INVALID KEY DISPLAY "BAD RW10".
           READ RFILE NEXT AT END DISPLAY "BAD END2".
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "NEXT2 " RREC " KEY " WS-KEY-E.
           READ RFILE NEXT AT END DISPLAY "NEXT3 AT END " WS-STAT.
           READ RFILE NEXT AT END DISPLAY "NEXT3 AT END " WS-STAT.
           READ RFILE NEXT AT END DISPLAY "NEXT4 AT END " WS-STAT.
           CLOSE RFILE.
           MOVE WS-USE TO WS-USE-E
           DISPLAY "USE COUNT AFTER SUCCESSES " WS-USE-E.
           READ RFILE NEXT AT END DISPLAY "BAD END3".
           MOVE WS-USE TO WS-USE-E
           DISPLAY "USE COUNT AFTER 47 " WS-USE-E.
           OPEN INPUT OFILE.
           MOVE WS-OUSE TO WS-OUSE-E
           DISPLAY "OPTIONAL OPEN " WS-OSTAT " OUSE=" WS-OUSE-E.
           CLOSE OFILE.
           EXIT PROGRAM.
       END PROGRAM RELCON.
      *>--- test
      *> id: 1985-GR-VIII_1_3_1-p3
      *> rules: [1985-GR-VIII.1.3.1-p3]
      *> accept: [85]
      *>---
      *> §1985:VIII.1.3.1 p3 (LANGUAGE CONCEPTS.). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-99 g2: VIII.1.3.1 p3 at --std 85. A relative file whose
      * records are described at 5 and 20 character positions; the
      * implementor may reserve any number of positions per record on
      * the medium, but each record read back must equal the record
      * written. Expected: R1=SHORT R2=LONGRECORD-TWENTY!! then
      * RELVAR OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "G2RELVAR.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD
           RECORD CONTAINS 5 TO 20 CHARACTERS.
       01  RSHORT PIC X(5).
       01  RLONG  PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-R1  PIC X(5).
       01  WS-R2  PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE 1 TO WS-KEY. MOVE "SHORT" TO RSHORT.
           WRITE RSHORT INVALID KEY DISPLAY "BAD W1".
           MOVE 2 TO WS-KEY. MOVE "LONGRECORD-TWENTY!!" TO RLONG.
           WRITE RLONG INVALID KEY DISPLAY "BAD W2".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           MOVE 2 TO WS-KEY.
           READ RFILE INVALID KEY DISPLAY "BAD R2".
           MOVE RLONG TO WS-R2.
           MOVE 1 TO WS-KEY.
           READ RFILE INVALID KEY DISPLAY "BAD R1".
           MOVE RSHORT TO WS-R1.
           CLOSE RFILE.
           DISPLAY "R1=" WS-R1 " R2=" WS-R2.
           IF WS-R1 = "SHORT" AND WS-R2 = "LONGRECORD-TWENTY!!"
               DISPLAY "RELVAR OK"
           ELSE
               DISPLAY "RELVAR FAIL"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM RELVAR.
      *>--- test
      *> id: g85_bf18_04
      *> rules: [1985-GR-VIII.1.3.4-1, 1985-GR-VIII.1.3.4-L2.1]
      *> accept: [85]
      *>---
      *> §1985:VIII.1.3.4 GR1 - "Successful Completion. The input-output
      *> statement was successfully executed." §1985:VIII.1.3.4 GRL2.1
      *> lists its three values for a relative file:
      *>   a. 00 - successful, no further information: every OPEN,
      *>      WRITE, READ, REWRITE, DELETE, START and CLOSE of RL.
      *>   b. 04 - "A READ statement is successfully executed but the
      *>      length of the record being processed does not conform to
      *>      the fixed file attributes for that file": not produced
      *>      here. WiseOwl COBOL validates the attributes at OPEN (39),
      *>      and the one way past that check, a reader opened on a
      *>      zero-byte file while another connector writes it, is an
      *>      OPEN of a file in the open mode, 41 at 85
      *>      (§1985:VII.1.3.5; kb/Work PB6161).
      *>   c. 05 - an OPEN of an OPTIONAL file that is not present; "If
      *>      the open mode is I-O or extend, the file has been
      *>      created": OPEN I-O OPT reports 05, and an OPEN INPUT after
      *>      its CLOSE finds the file (00) and empty (READ NEXT, at end
      *>      10).
      *> By §1985:VIII.1.3.4 no USE AFTER STANDARD EXCEPTION procedure
      *> runs for a Successful Completion condition: USE-COUNT stays 0
      *> through every 00 and 05 above. A last READ NEXT on RL with
      *> no AT END phrase is the at end condition, which is not
      *> successful (§1985:VIII.4.5.4 GR10c: the procedure runs once,
      *> so the 0 is not a procedure that never fires. Each leg fails on
      *> a wrong status value or a USE procedure run for a success.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1804.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL ASSIGN TO "G85BF1804A.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RL-KEY
               FILE STATUS IS RL-ST.
           SELECT OPTIONAL OPT ASSIGN TO "G85BF1804B.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS OPT-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RL.
       01  RL-REC PIC X(6).
       FD  OPT.
       01  OPT-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  RL-ST PIC XX.
       01  OPT-ST PIC XX.
       01  RL-KEY PIC 9(4).
       01  USE-COUNT PIC 9 VALUE 0.
       01  USE-COUNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RL-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RL OPT.
       RL-ERR-PARA.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE RAN " RL-ST.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
      * Status 00 on each statement of a relative file.
           OPEN OUTPUT RL.
           DISPLAY "A OPEN-OUTPUT " RL-ST.
           MOVE 1 TO RL-KEY.
           MOVE "REC001" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "W1 INVALID".
           DISPLAY "A WRITE-1 " RL-ST.
           MOVE 2 TO RL-KEY.
           MOVE "REC002" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "W2 INVALID".
           DISPLAY "A WRITE-2 " RL-ST.
           CLOSE RL.
           DISPLAY "A CLOSE " RL-ST.
           OPEN I-O RL.
           DISPLAY "A OPEN-I-O " RL-ST.
           MOVE 2 TO RL-KEY.
           READ RL INVALID KEY DISPLAY "R2 INVALID".
           DISPLAY "A READ " RL-ST " " RL-REC.
           MOVE "REC00X" TO RL-REC.
           REWRITE RL-REC INVALID KEY DISPLAY "RW INVALID".
           DISPLAY "A REWRITE " RL-ST.
           MOVE 1 TO RL-KEY.
           DELETE RL INVALID KEY DISPLAY "DEL INVALID".
           DISPLAY "A DELETE " RL-ST.
           MOVE 1 TO RL-KEY.
           START RL KEY IS NOT LESS THAN RL-KEY
               INVALID KEY DISPLAY "START INVALID".
           DISPLAY "A START " RL-ST.
           READ RL NEXT RECORD AT END DISPLAY "N1 AT END".
           DISPLAY "A READ-NEXT " RL-ST " " RL-REC.
      * Status 05 on the OPEN of an absent OPTIONAL file.
           OPEN I-O OPT.
           DISPLAY "C OPEN-I-O " OPT-ST.
           CLOSE OPT.
           DISPLAY "C CLOSE " OPT-ST.
           OPEN INPUT OPT.
           DISPLAY "C REOPEN " OPT-ST.
           READ OPT NEXT RECORD AT END DISPLAY "C EMPTY".
           DISPLAY "C READ " OPT-ST.
           CLOSE OPT.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE-COUNT " USE-COUNT-E.
      * The procedure is live: an at end READ with no AT END phrase.
           READ RL NEXT RECORD.
           DISPLAY "D READ-NEXT " RL-ST.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE-COUNT " USE-COUNT-E.
           CLOSE RL.
           EXIT PROGRAM.
       END PROGRAM G85BF1804.
      *>--- test
      *> id: g85_bf29_01
      *> rules: [1985-GR-VIII.1.3.4-2, 1985-GR-VIII.1.3.4-L2.2]
      *> accept: [85]
      *>---
      * §1985:VIII.1.3.4 GR2 - "A sequential READ statement was
      * unsuccessfully executed as a result of an at end condition": each
      * at end leg below takes AT END, skips NOT AT END, and leaves a status
      * whose first character is 1.
      * §1985:VIII.1.3.4 GRL2.2 - the three at end statuses of a relative
      * file: a.1 end of file reached -> 10 (A3); a.2 first sequential READ
      * of an absent OPTIONAL input file -> 10 (O1); b. relative record
      * number with more significant digits than the RELATIVE KEY item -> 14
      * (S2: record 12 against SK PIC 9).
      * Records 3 and 12 are written through a connector whose key is
      * PIC 99; RS (key PIC 9) and RA (key PIC 99) read the same file
      * sequentially. §1985:VIII.4.5.4 GR14 moves the record number to the
      * relative key on each successful READ (S1, A1, A2).
      * A leg fails if the overflow gives 00/10 instead of 14, if the
      * absent optional file reads as anything but 10, or if a successful
      * READ takes AT END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2901.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW ASSIGN TO "g85bf2901.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WK
               FILE STATUS IS FS-W.
           SELECT RS ASSIGN TO "g85bf2901.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS SK
               FILE STATUS IS FS-S.
           SELECT RA ASSIGN TO "g85bf2901.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS AK
               FILE STATUS IS FS-A.
           SELECT OPTIONAL RO ASSIGN TO "g85bf2901n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS-O.
       DATA DIVISION.
       FILE SECTION.
       FD  RW.
       01  WREC PIC X(5).
       FD  RS.
       01  SREC PIC X(5).
       FD  RA.
       01  AREC PIC X(5).
       FD  RO.
       01  OREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WK   PIC 99.
       01  SK   PIC 9.
       01  AK   PIC 99.
       01  FS-W PIC XX.
       01  FS-S PIC XX.
       01  FS-A PIC XX.
       01  FS-O PIC XX.
       01  SK-E PIC X.
       01  AK-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RW.
           MOVE 3 TO WK.
           MOVE "REC03" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W3 INVALID " FS-W.
           MOVE 12 TO WK.
           MOVE "REC12" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W12 INVALID " FS-W.
           CLOSE RW.
           OPEN INPUT RS.
           READ RS AT END
           DISPLAY "S1 AT END " FS-S
               NOT AT END
               MOVE SK TO SK-E
               DISPLAY "S1 READ " SREC " " FS-S " " SK-E.
           READ RS AT END
           DISPLAY "S2 AT END " FS-S
               NOT AT END
               MOVE SK TO SK-E
               DISPLAY "S2 READ " SREC " " FS-S " " SK-E.
           CLOSE RS.
           OPEN INPUT RA.
           READ RA AT END
           DISPLAY "A1 AT END " FS-A
               NOT AT END
               MOVE AK TO AK-E
               DISPLAY "A1 READ " AREC " " FS-A " " AK-E.
           READ RA AT END
           DISPLAY "A2 AT END " FS-A
               NOT AT END
               MOVE AK TO AK-E
               DISPLAY "A2 READ " AREC " " FS-A " " AK-E.
           READ RA AT END
           DISPLAY "A3 AT END " FS-A
               NOT AT END
               MOVE AK TO AK-E
               DISPLAY "A3 READ " AREC " " FS-A " " AK-E.
           CLOSE RA.
           OPEN INPUT RO.
           DISPLAY "O0 OPEN " FS-O.
           READ RO AT END
           DISPLAY "O1 AT END " FS-O
               NOT AT END
               DISPLAY "O1 READ " FS-O.
           CLOSE RO.
           EXIT PROGRAM.
       END PROGRAM G85BF2901.
      *>--- test
      *> id: g85_bf26_02
      *> rules: [1985-GR-VIII.1.3.4-3, 1985-GR-VIII.1.3.5-1]
      *> accept: [85]
      *>---
      *> §1985:VIII.1.3.4 GR3 - a relative-file statement that meets
      *> the invalid key condition is unsuccessfully executed: the
      *> duplicate WRITE leaves record 1 as it was (reread line RD1).
      *> §1985:VIII.1.3.5 GR1 - the I-O status is set to a value
      *> indicating the invalid key condition before the INVALID KEY
      *> imperative runs: 22 for the duplicate WRITE, 23 for the
      *> random READ, REWRITE, DELETE and START of an absent record
      *> (§1985:VIII.1.3.4, I-O Status = 22 and 23). Each status is
      *> planted as 99 first, so a statement that does not set it,
      *> or sets it after the imperative, prints 99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2602.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "bf2602.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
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
       P-1.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "ONE-01" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "W0 INV " WS-STAT.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "DUP-01" TO REL-REC.
           MOVE "99" TO WS-STAT.
           WRITE REL-REC INVALID KEY DISPLAY "WR " WS-STAT.
           MOVE 5 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           READ REL-FILE INVALID KEY DISPLAY "RD " WS-STAT.
           MOVE 6 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           REWRITE REL-REC INVALID KEY DISPLAY "RW " WS-STAT.
           MOVE 7 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           DELETE REL-FILE INVALID KEY DISPLAY "DL " WS-STAT.
           MOVE 9 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY
               INVALID KEY DISPLAY "ST " WS-STAT.
           MOVE 1 TO WS-KEY.
           READ REL-FILE INVALID KEY DISPLAY "RD1 MISSING".
           DISPLAY "RD1 " REL-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2602.
      *>--- test
      *> id: 1985-GR-VIII_1_3_4-4
      *> rules: [1985-GR-VIII.1.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:VIII.1.3.4 GR4 (LANGUAGE CONCEPTS.). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERMERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO NOSUCHFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       77  WS-STAT PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RFILE.
       ERR-PARA.
           DISPLAY "DECL " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT RFILE.
           DISPLAY "EXCEPTION PROCEDURE NOT EXECUTED".
           EXIT PROGRAM.
       END PROGRAM PERMERR.
      *>--- test
      *> id: g85_f15_02
      *> rules: [1985-GR-VIII.1.3.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.1.3.4 GR4 - permanent error: any specified exception
      *> procedures are executed. Legs: (a) CLOSE WITH LOCK then OPEN
      *> INPUT fails with the permanent-error status 38 and the USE
      *> procedure runs; (b) OPEN INPUT of a non-optional file that is
      *> not present fails with 35 and the USE procedure runs. Each OPEN
      *> is then repeated once. A failed OPEN leaves the connector
      *> closed, which is WiseOwl COBOL's documented corrected state
      *> (docs/conformance/7/DOC-A.1-105), so the second OPEN is a fresh
      *> OPEN that meets the same lock or absence again and runs the USE
      *> procedure again; it does not witness persistence. A leg fails
      *> if the OPEN succeeds, if the status is not the derived 38 or
      *> 35, or if the USE procedure is skipped. NOT WITNESSED: the
      *> third sentence of §1985:VIII.1.3.4 GR4 (the condition 'remains
      *> in effect for all subsequent input-output operations'). In
      *> relative I-O it is reached only through status '30' on an open
      *> connector (relative files have no '34'; their boundary status
      *> is 24), and '30' cannot be raised deterministically. This case
      *> does not cover that clause. Control continuing after the USE
      *> procedure for a critical status is the implementor's choice
      *> (§1985:VIII.4.8.4 GR6), and WiseOwl COBOL continues with the
      *> next statement (docs/conformance/3.5, kb/Work PB5591). Statuses
      *> 35 and 38: §1985:VIII.1.3.4 GRL2.4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1502.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO G85F15RA
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-RK1
               FILE STATUS IS WS-STAT1.
           SELECT F2 ASSIGN TO G85F15RN
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-RK2
               FILE STATUS IS WS-STAT2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(10).
       FD  F2
           LABEL RECORDS ARE STANDARD.
       01  F2-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT1 PIC XX VALUE SPACES.
       01  WS-STAT2 PIC XX VALUE SPACES.
       01  WS-RK1 PIC 9(4) VALUE 0.
       01  WS-RK2 PIC 9(4) VALUE 0.
       01  WS-USES1 PIC 9 VALUE 0.
       01  WS-USES2 PIC 9 VALUE 0.
       01  WS-USES1-E PIC X.
       01  WS-USES2-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR1-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR1-PARA.
           ADD 1 TO WS-USES1.
           MOVE WS-USES1 TO WS-USES1-E
           DISPLAY "USE F1 " WS-USES1-E " STATUS " WS-STAT1.
       ERR2-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       ERR2-PARA.
           ADD 1 TO WS-USES2.
           MOVE WS-USES2 TO WS-USES2-E
           DISPLAY "USE F2 " WS-USES2-E " STATUS " WS-STAT2.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "ABCDEFGHIJ" TO F1-REC.
           WRITE F1-REC.
           DISPLAY "WRITE F1 " WS-STAT1.
           CLOSE F1 WITH LOCK.
           DISPLAY "CLOSE F1 " WS-STAT1.
           OPEN INPUT F1.
           MOVE WS-USES1 TO WS-USES1-E
           DISPLAY "OPEN F1 #1 " WS-STAT1 " USES " WS-USES1-E.
           OPEN INPUT F1.
           MOVE WS-USES1 TO WS-USES1-E
           DISPLAY "OPEN F1 #2 " WS-STAT1 " USES " WS-USES1-E.
           OPEN INPUT F2.
           MOVE WS-USES2 TO WS-USES2-E
           DISPLAY "OPEN F2 #1 " WS-STAT2 " USES " WS-USES2-E.
           OPEN INPUT F2.
           MOVE WS-USES2 TO WS-USES2-E
           DISPLAY "OPEN F2 #2 " WS-STAT2 " USES " WS-USES2-E.
           EXIT PROGRAM.
       END PROGRAM G85F1502.
      *>--- test
      *> id: 1985-GR-VIII_1_3_4-5
      *> rules: [1985-GR-VIII.1.3.4-5]
      *> accept: [85]
      *>---
      *> §1985:VIII.1.3.4 GR5 (LANGUAGE CONCEPTS.). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELLOG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO RELLOGA
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO RELLOGB
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FA
           LABEL RECORDS ARE STANDARD.
       01  RA PIC X(10).
       FD  FB
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON LEN-B.
       01  RB PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST-A PIC XX VALUE "00".
       01  ST-B PIC XX VALUE "00".
       01  LEN-B PIC 9(2) VALUE 6.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DA SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FA.
       DA-P.
           DISPLAY "SEQUENCE " ST-A.
           MOVE 1 TO LEN-B.
           MOVE "X" TO RB.
           WRITE RB.
           DISPLAY "USE PROCEDURE OF FB NOT EXECUTED".
           EXIT PROGRAM.
       DB SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FB.
       DB-P.
           DISPLAY "LIMIT " ST-B.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       M1.
           OPEN OUTPUT FB.
           MOVE "ABCDEF" TO RB.
           WRITE RB.
           DISPLAY "IN LIMIT " ST-B.
           CLOSE FA.
           DISPLAY "USE PROCEDURE OF FA NOT EXECUTED".
           EXIT PROGRAM.
       END PROGRAM RELLOG.
      *>--- test
      *> id: g85_f16_02
      *> rules: [1985-GR-VIII.1.3.4-5, 1985-GR-VIII.1.3.5-L2.1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.1.3.4 GR5 - the logic error class of a relative
      *> file. File RS (sequential access) makes the improper
      *> sequences §1985:VIII.1.3.4 GRL2.5 gives one value each: 41
      *> OPEN of an open file, 47 READ of a file open OUTPUT, 42 CLOSE
      *> of a closed file, 43 REWRITE and DELETE in I-O mode with no
      *> successful READ before them, 46 READ after the at end
      *> condition, 49 DELETE of a file open INPUT after a successful
      *> READ. The second cause GR5 names, violating a limit defined
      *> by the user, is leg L44 on file RV: a WRITE of 3 characters
      *> where RECORD IS VARYING allows 4 to 10 is unsuccessful
      *> (§1985:VII.3.8.4 GR10, §1985:VIII.4.9.4 GR8) with 44
      *> (§1985:VIII.1.3.4 GRL2.5 d, item 1, level-2 text).
      *> Lines L41..L44 pin GR5: status key 1 must be 4.
      *> §1985:VIII.1.3.5 GRL2.1 - file DYNF (dynamic access): each
      *> statement carries INVALID KEY and NOT INVALID KEY and raises
      *> an exception that is not an invalid key condition (48 WRITE
      *> on a file open INPUT, 49 REWRITE and DELETE on it, 47 READ
      *> and START of a closed file). The USE procedure must run
      *> (USE2 line) and control must go on to the next statement:
      *> no IK- line (the condition is not an invalid key) and no
      *> NIK- line (an exception exists, so GRL2.2's NOT INVALID KEY
      *> transfer does not apply). The first WRITE succeeds and shows
      *> the NOT INVALID KEY branch as a contrast.
      *> After a critical 4x status the implementor determines the
      *> action (§1985:VIII.4.8.4 GR6); WiseOwl COBOL continues with
      *> the next executable statement (docs/conformance/3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1602.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RS ASSIGN TO "g85f1602s.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT DYNF ASSIGN TO "g85f1602d.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK2
               FILE STATUS IS FS2.
           SELECT RV ASSIGN TO "g85f1602v.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RS
           LABEL RECORDS ARE STANDARD.
       01  RSREC               PIC X(8).
       FD  DYNF
           LABEL RECORDS ARE STANDARD.
       01  RDREC               PIC X(8).
       FD  RV
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 4 TO 10 CHARACTERS
               DEPENDING ON RL.
       01  RVREC               PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS.
           05 FS-1             PIC X.
           05 FS-2             PIC X.
       01  FS2                 PIC XX.
       01  RK2                 PIC 9(4).
       01  RL                  PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RS SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RS RV.
       D-RS-P.
           DISPLAY "USE " FS.
       D-DYNF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON DYNF.
       D-DYNF-P.
           DISPLAY "USE2 " FS2.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       M-41.
           OPEN OUTPUT RS.
           MOVE "REC1" TO RSREC.
           WRITE RSREC.
           DISPLAY "W1 " FS.
           OPEN OUTPUT RS.
           DISPLAY "L41 " FS " KEY1 " FS-1.
       M-47.
           READ RS.
           DISPLAY "L47 " FS " KEY1 " FS-1.
       M-42.
           CLOSE RS.
           DISPLAY "C1 " FS.
           CLOSE RS.
           DISPLAY "L42 " FS " KEY1 " FS-1.
       M-43.
           OPEN I-O RS.
           DISPLAY "OPEN2 " FS.
           MOVE "NEW1" TO RSREC.
           REWRITE RSREC.
           DISPLAY "L43R " FS " KEY1 " FS-1.
           DELETE RS.
           DISPLAY "L43D " FS " KEY1 " FS-1.
       M-46.
           READ RS.
           DISPLAY "R1 " FS " " RSREC.
           READ RS.
           DISPLAY "R2 " FS.
           READ RS.
           DISPLAY "L46 " FS " KEY1 " FS-1.
           CLOSE RS.
       M-49.
           OPEN INPUT RS.
           READ RS.
           DISPLAY "R3 " FS " " RSREC.
           DELETE RS.
           DISPLAY "L49 " FS " KEY1 " FS-1.
           CLOSE RS.
       M-44.
           OPEN OUTPUT RV.
           MOVE "A001" TO RVREC.
           MOVE 3 TO RL.
           WRITE RVREC.
           DISPLAY "L44 " FS " KEY1 " FS-1.
           CLOSE RV.
       M-DYNF.
           OPEN OUTPUT DYNF.
           MOVE 1 TO RK2.
           MOVE "DREC1" TO RDREC.
           WRITE RDREC
               INVALID KEY DISPLAY "IK-W0"
               NOT INVALID KEY DISPLAY "NIK-W0"
           END-WRITE.
           CLOSE DYNF.
           OPEN INPUT DYNF.
           MOVE 2 TO RK2.
           WRITE RDREC
               INVALID KEY DISPLAY "IK-W"
               NOT INVALID KEY DISPLAY "NIK-W"
           END-WRITE.
           DISPLAY "N48 " FS2.
           MOVE 1 TO RK2.
           REWRITE RDREC
               INVALID KEY DISPLAY "IK-RW"
               NOT INVALID KEY DISPLAY "NIK-RW"
           END-REWRITE.
           DISPLAY "N49R " FS2.
           DELETE DYNF
               INVALID KEY DISPLAY "IK-D"
               NOT INVALID KEY DISPLAY "NIK-D"
           END-DELETE.
           DISPLAY "N49D " FS2.
           CLOSE DYNF.
           READ DYNF
               INVALID KEY DISPLAY "IK-DYNF"
               NOT INVALID KEY DISPLAY "NIK-DYNF"
           END-READ.
           DISPLAY "N47R " FS2.
           START DYNF KEY IS EQUAL TO RK2
               INVALID KEY DISPLAY "IK-ST"
               NOT INVALID KEY DISPLAY "NIK-ST"
           END-START.
           DISPLAY "N47S " FS2.
           EXIT PROGRAM.
       END PROGRAM G85F1602.
      *>--- test
      *> id: 1985-GR-VIII_1_3_4-6
      *> rules: [1985-GR-VIII.1.3.4-6]
      *> accept: [85]
      *>---
      *> §1985:VIII.1.3.4 GR6 (LANGUAGE CONCEPTS.). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "RECORD-ONE" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "BAD WRITE".
           DISPLAY "WRITE " WS-STAT.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 2 TO WS-KEY.
           READ REL-FILE INVALID KEY DISPLAY "NOT FOUND".
           DISPLAY "READ " WS-STAT.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RELST.
      *>--- test
      *> id: 1985-GR-VIII_1_3_4-L2_3
      *> rules: [1985-GR-VIII.1.3.4-L2.3]
      *> accept: [85]
      *>---
      *> §1985:VIII.1.3.4 GRL2.3 (LANGUAGE CONCEPTS.). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witnesses-85m drafting pass (a
      *> first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELIKY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "REL85M.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS1.
           SELECT OPTIONAL RLO ASSIGN TO "NONE85M.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS2.
           SELECT RLS ASSIGN TO "SEQ85M.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK1
               FILE STATUS IS FS3.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF.
       01  RFR PIC X(4).
       FD  RLO.
       01  ROR PIC X(4).
       FD  RLS.
       01  RSR PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 99.
       01  RK1 PIC 9.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       01  FS3 PIC XX.
       01  N PIC 99 VALUE 0.
       01  CNT PIC 99 VALUE 0.
       01  CNT-E PIC Z9.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RLF.
           MOVE 2 TO RK.
           MOVE "AAAA" TO RFR.
           WRITE RFR INVALID KEY
           DISPLAY "W1 INVALID".
           DISPLAY "W1 " FS1.
           MOVE "BBBB" TO RFR.
           WRITE RFR INVALID KEY
           DISPLAY "W2 INVALID".
           DISPLAY "W2 " FS1.
           CLOSE RLF.
           OPEN INPUT RLF.
           MOVE 5 TO RK.
           READ RLF INVALID KEY
           DISPLAY "R1 INVALID".
           DISPLAY "R1 " FS1.
           CLOSE RLF.
           OPEN INPUT RLO.
           DISPLAY "O1 " FS2.
           MOVE 1 TO RK.
           READ RLO INVALID KEY
           DISPLAY "R2 INVALID".
           DISPLAY "R2 " FS2.
           CLOSE RLO.
           OPEN OUTPUT RLS.
           PERFORM WRITE-RLS 10 TIMES.
           CLOSE RLS.
           MOVE CNT TO CNT-E
           DISPLAY "S OK " CNT-E.
           EXIT PROGRAM.
       WRITE-RLS.
           ADD 1 TO N.
           MOVE "CCCC" TO RSR.
           WRITE RSR INVALID KEY
           MOVE N TO N-E
           DISPLAY "S" N-E " INVALID " FS3.
           IF FS3 = "00" ADD 1 TO CNT.
       END PROGRAM RELIKY.
