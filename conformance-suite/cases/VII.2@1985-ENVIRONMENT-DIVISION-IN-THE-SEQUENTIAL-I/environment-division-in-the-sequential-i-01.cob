      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_2_12-p1
      *> rules: [1985-GR-VII.2.12-p1, 1985-GR-VII.3.5.1-p1, 1985-GR-VII.3.9.1-p1, 1985-GR-VII.4.4.1-p1, 1985-GR-VII.4.5.1-p1, 1985-GR-VII.4.6.1-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.2.12 p1; §1985:VII.3.5.1 p1; §1985:VII.3.9.1 p1;
      *> §1985:VII.4.4.1 p1; §1985:VII.4.5.1 p1; §1985:VII.4.6.1 p1
      *> (ENVIRONMENT DIVISION IN THE SEQUENTIAL I-O MODULE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-13.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-13 probe: 1985 Sequential I-O obsolete elements accepted at
      * --std 85 (RERUN, LABEL RECORDS, VALUE OF, DATA RECORDS) and the
      * FD, OPEN, WRITE, CLOSE, READ, REWRITE, USE functions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQOBS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "S13SEQOBS.DAT"
               FILE STATUS IS WS-STAT.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY 100 RECORDS OF SFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD
           VALUE OF FILE-ID IS "S13SEQOBS.DAT"
           DATA RECORD IS SREC.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-USE  PIC 9 VALUE 0.
       01  WS-USE-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SFILE.
       ERR-PARA.
           ADD 1 TO WS-USE.
           DISPLAY "USE RAN STATUS " WS-STAT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT SFILE.
           MOVE "AAAAAAAAAA" TO SREC.
           WRITE SREC.
           MOVE "BBBBBBBBBB" TO SREC.
           WRITE SREC.
           CLOSE SFILE.
           DISPLAY "WRITE+CLOSE " WS-STAT.
           OPEN I-O SFILE.
           READ SFILE AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ1 " SREC " " WS-STAT.
           MOVE "CCCCCCCCCC" TO SREC.
           REWRITE SREC.
           DISPLAY "REWRITE " WS-STAT.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           READ SFILE AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ1 " SREC.
           READ SFILE AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ2 " SREC.
           READ SFILE AT END DISPLAY "AT END " WS-STAT.
           CLOSE SFILE.
           REWRITE SREC.
           MOVE WS-USE TO WS-USE-E
           DISPLAY "USE COUNT " WS-USE-E.
           EXIT PROGRAM.
       END PROGRAM SEQOBS.
      *>--- test
      *> id: 1985-GR-VII_2_12-p1-use-85
      *> rules: [1985-GR-VII.2.12-p1, 1985-GR-VII.3.5.1-p1, 1985-GR-VII.3.9.1-p1, 1985-GR-VII.4.4.1-p1, 1985-GR-VII.4.5.1-p1, 1985-GR-VII.4.6.1-p1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "The execution of a REWRITE statement is
      *> attempted on a file not open in the I-O mode"
      *> A sequential file with RERUN, VALUE OF and DATA RECORD
      *> entries is written, read, rewritten and read to its end; a
      *> REWRITE of the file reopened INPUT, after a successful READ,
      *> ends 49 and the USE procedure runs once. The READ before it
      *> leaves 49 the only applicable value: a REWRITE not preceded
      *> by a successful READ is 43 as well, and "If more than one
      *> value applies, the implementor determines" which
      *> (§1985:VII.1.3.5 p5).
      *> Sibling of the withdrawn 1985-GR-VII_2_12-p1 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQOBSU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "S13SEQOBS.DAT"
               FILE STATUS IS WS-STAT.
       I-O-CONTROL.
           RERUN ON SYSRR EVERY 100 RECORDS OF SFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD
           VALUE OF FILE-ID IS "S13SEQOBS.DAT"
           DATA RECORD IS SREC.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-USE  PIC 9 VALUE 0.
       01  WS-USE-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SFILE.
       ERR-PARA.
           ADD 1 TO WS-USE.
           DISPLAY "USE RAN STATUS " WS-STAT.
           MOVE WS-USE TO WS-USE-E
           DISPLAY "USE COUNT " WS-USE-E.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT SFILE.
           MOVE "AAAAAAAAAA" TO SREC.
           WRITE SREC.
           MOVE "BBBBBBBBBB" TO SREC.
           WRITE SREC.
           CLOSE SFILE.
           DISPLAY "WRITE+CLOSE " WS-STAT.
           OPEN I-O SFILE.
           READ SFILE AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ1 " SREC " " WS-STAT.
           MOVE "CCCCCCCCCC" TO SREC.
           REWRITE SREC.
           DISPLAY "REWRITE " WS-STAT.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           READ SFILE AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ1 " SREC.
           READ SFILE AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ2 " SREC.
           READ SFILE AT END DISPLAY "AT END " WS-STAT.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           READ SFILE AT END DISPLAY "UNEXPECTED END".
           REWRITE SREC.
           DISPLAY "UNREACHED".
           STOP RUN.
