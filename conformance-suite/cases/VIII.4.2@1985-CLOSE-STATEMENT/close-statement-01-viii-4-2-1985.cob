      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_4_2_2
      *> rules: [1985-FMT-VIII.4.2.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.2.2 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSETST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELCL1"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT QFILE ASSIGN TO "RELCL2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT2.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       FD  QFILE.
       01  QREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-STAT2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           OPEN OUTPUT QFILE.
           MOVE "HELLO" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE 1 FAILED".
           MOVE "WORLD" TO QREC.
           WRITE QREC INVALID KEY DISPLAY "WRITE 2 FAILED".
           CLOSE RFILE QFILE.
           DISPLAY "CLOSE1 " WS-STAT " " WS-STAT2.
           OPEN INPUT RFILE.
           OPEN INPUT QFILE.
           READ RFILE AT END DISPLAY "EOF 1".
           DISPLAY RREC.
           READ QFILE AT END DISPLAY "EOF 2".
           DISPLAY QREC.
           CLOSE RFILE WITH LOCK QFILE.
           DISPLAY "CLOSE2 " WS-STAT " " WS-STAT2.
           EXIT PROGRAM.
       END PROGRAM CLOSETST.
      *>--- test
      *> id: pb140_close_status-relative-use-85
      *> rules: [1985-GR-VIII.4.2.4-1, 1985-GR-VIII.4.2.4-3, 1985-GR-VIII.4.2.4-4, 1985-GR-VIII.4.2.4-6]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of pb140_close_status, for the 1985 rules of VIII.4.2.4, with S and G
      *> relative files: every successful CLOSE and the OPTIONAL file legs come first; the one critical status of
      *> the run, 42 of a CLOSE of a file that is not in an open mode (GR1: "A CLOSE statement may only be executed for a
      *> file in an open mode."; a CLOSE leaves the open mode, GR6), is displayed by the USE procedure of S, which ends
      *> the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140CSU.
      *> §1985:VIII.4.2.4 GR4: "If an optional input file is not present, no end-of-file processing is performed for
      *> the file and the file position indicator is unchanged": the CLOSE of the absent OPTIONAL file G answers 00.
      *> GR6: following the successful CLOSE the file is removed from the open mode, so it opens again (00, never the
      *> 41 of an OPEN of an open file) and a second CLOSE of it is unsuccessful (GR1).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb140cs.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL G ASSIGN TO "pb140csg.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-GT.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       FD G.
       01 G-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-GT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       S-ERR-PARA.
           DISPLAY "CLOSE2=" WS-ST
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN.
           OPEN OUTPUT S
           DISPLAY "OPENS=" WS-ST
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S
           DISPLAY "CLOSE1=" WS-ST
           OPEN INPUT S
           DISPLAY "REOPEN=" WS-ST
           CLOSE S
           DISPLAY "CLOSE3=" WS-ST
           OPEN INPUT G
           DISPLAY "OPTG=" WS-GT
           CLOSE G
           DISPLAY "GCLOSE=" WS-GT
           CLOSE S
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM PB140CSU.
      *>--- test
      *> id: 1985-GR-VIII_4_2_4-2
      *> rules: [1985-GR-VIII.4.2.4-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.2.4 GR2 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RFILE.
       ERR-PARA.
           DISPLAY "OPEN AFTER LOCK " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE "FIRST" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           MOVE "SECOND" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE RFILE.
           DISPLAY "CLOSE OUTPUT " WS-STAT.
           OPEN INPUT RFILE.
           READ RFILE
               AT END DISPLAY "READ FAILED".
           DISPLAY RREC.
           CLOSE RFILE.
           DISPLAY "CLOSE INPUT " WS-STAT.
           OPEN I-O RFILE.
           DISPLAY "OPEN AFTER CLOSE " WS-STAT.
           CLOSE RFILE WITH LOCK.
           DISPLAY "CLOSE WITH LOCK " WS-STAT.
           OPEN INPUT RFILE.
           DISPLAY "USE PROCEDURE NOT EXECUTED".
           EXIT PROGRAM.
       END PROGRAM RELCLS.
