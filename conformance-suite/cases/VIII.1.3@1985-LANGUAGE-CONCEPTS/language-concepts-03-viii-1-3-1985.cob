      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-rel-critical-status-continues-85
      *> rules: [1985-GR-VIII.1.3.4-p3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VIII.1.3.4 (cite.py: OK): "any that begin with the digit 3 or 4"
      *> Relative file: 3x and 4x statuses are critical; with a FILE STATUS clause
      *> and no USE procedure the run unit continues (DOC-A.1-103).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRITRFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "NOSUCHREL85P11.DAT"
               ORGANIZATION IS RELATIVE
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT RFILE.
           DISPLAY "AFTER OPEN " WS-STAT.
           READ RFILE
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END"
           END-READ.
           DISPLAY "AFTER READ " WS-STAT.
           EXIT PROGRAM.
       END PROGRAM CRITRFS.
      *>--- test
      *> id: pb6888-rel-critical-use-85
      *> rules: [1985-GR-VIII.1.3.4-p3]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of pb5924-rel-critical-after-use-85. §1985:VIII.1.3.4 p3:
      *> "any that begin with the digit 3 or 4": the OPEN INPUT of a relative file that is not
      *> there ends with an I-O status of class 3, a critical one, and the applicable USE AFTER
      *> STANDARD EXCEPTION procedure runs with the status already set. The procedure ends the
      *> run unit with STOP RUN, so the action the implementor determines after it has nothing to
      *> decide; the statement after the OPEN is not reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "NOSUCHREL6888.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT RFILE.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM PB6888RC.
      *>--- test
      *> id: 1985-GR-VIII_1_3_5-3
      *> rules: [1985-GR-VIII.1.3.5-3]
      *> accept: [85]
      *>---
      *> §1985:VIII.1.3.5 GR3 (LANGUAGE CONCEPTS.). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELFIL ASSIGN TO "RELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RELFIL
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RELFIL.
       ERR-PARA.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           OPEN OUTPUT RELFIL.
           MOVE 1 TO RK.
           MOVE "A" TO RREC.
           WRITE RREC.
           CLOSE RELFIL.
           OPEN INPUT RELFIL.
           MOVE 5 TO RK.
           READ RELFIL.
           DISPLAY "AFTER " FS.
           CLOSE RELFIL.
           EXIT PROGRAM.
       END PROGRAM RELIK.
      *>--- test
      *> id: pb6888-rel-exception-not-invalid-key-85
      *> rules: [1985-GR-VIII.1.3.5-L2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of the DYNF leg of g85_f16_02. §1985:VIII.1.3.5 GRL2.1:
      *> "If an exception condition which is not an invalid key condition exists, control is
      *> transferred according to the rules of the USE statement following the execution of any
      *> USE AFTER EXCEPTION procedure associated with the file connector." A WRITE to a file
      *> open INPUT is no invalid key condition (status 48, §1985:VIII.1.3.4 GRL2.5), so
      *> neither its INVALID KEY nor its NOT INVALID KEY phrase runs: the USE procedure does, and
      *> it ends the run unit with STOP RUN (one critical status in the run). The first WRITE
      *> succeeds and shows the NOT INVALID KEY branch as the contrast.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888EX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYNF ASSIGN TO "pb6888exd.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK2
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  DYNF
           LABEL RECORDS ARE STANDARD.
       01  RDREC               PIC X(8).
       WORKING-STORAGE SECTION.
       01  FS2                 PIC XX.
       01  RK2                 PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-DYNF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON DYNF.
       D-DYNF-P.
           DISPLAY "USE2 " FS2.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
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
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM PB6888EX.
