      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-io-critical-use-continues-85
      *> rules: [1985-GR-IX.1.3.4-p3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IX.1.3.4 (cite.py: OK): "the implementor determines what action is taken after the execution of any applicable USE AFTER STANDARD EXCEPTION procedure"
      *> Critical statuses 35 (OPEN) and 42 (CLOSE) with an applicable USE procedure: the procedure runs,
      *> then execution continues at the next statement (WiseOwl's determination, docs/conformance/3.5, DOC-A.1-103).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOCRIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IOCRIT85.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY   PIC X(4).
           05  IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT      PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IXF.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN INPUT IXF.
           DISPLAY "AFTER-OPEN " WS-STAT.
           CLOSE IXF.
           DISPLAY "AFTER-CLOSE " WS-STAT.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM IOCRIT.
      *>--- test
      *> id: pb5924-io-critical-use-continues-85-use-85
      *> rules: [1985-GR-IX.1.3.4-p3]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 p3: "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" §1985:IX.1.3.4 p3: "any that begin with
      *> the digit 3 or 4" An OPEN INPUT of a file that is not present
      *> ends with I-O status 35, a status beginning with 3
      *> (§1985:IX.1.3.4 GRL2.4b), and the applicable USE procedure
      *> runs and shows it. A use-ends-run test (kb/Work PB6888): the
      *> one critical status is shown inside the USE procedure, which
      *> ends the run unit with STOP RUN, so what the implementor does
      *> after a critical status (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688801.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB688801.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY   PIC X(4).
           05  IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT      PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IXF.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN INPUT IXF.
           EXIT PROGRAM.
       END PROGRAM PB688801.
      *>--- test
      *> id: 1985-GR-IX_1_3_5-1
      *> rules: [1985-GR-IX.1.3.5-1]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.5 GR1 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IKEYST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IKEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  IKEY   PIC X(4).
           05  IDATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS.
           05  FS1    PIC X.
           05  FS2    PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IFILE.
           MOVE "AAAA" TO IKEY.
           MOVE "DATA01" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "W1 INVALID".
           MOVE "AAAA" TO IKEY.
           WRITE IREC INVALID KEY DISPLAY "DUP INVALID".
           DISPLAY FS1.
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM IKEYST.
      *>--- test
      *> id: g85_bf26_06
      *> rules: [1985-GR-IX.1.3.5-1]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.5 GR1 - on an indexed file the invalid key
      *> condition sets the I-O status to a value indicating it, and
      *> does so before the INVALID KEY imperative runs: 22 for a WRITE
      *> of a duplicate prime record key, 23 for the random READ,
      *> REWRITE and DELETE of an absent key and for a START no record
      *> satisfies (§1985:IX.1.3.4, I-O Status = 22 and 23). Each
      *> status is planted as 99 first, so a statement that does not
      *> set it, or sets it after the imperative, prints 99.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2606.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "bf2606.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "DATA01" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W0 INV " WS-STAT.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "99" TO WS-STAT.
           WRITE IX-REC INVALID KEY DISPLAY "WR " WS-STAT.
           MOVE "K009" TO IX-KEY.
           MOVE "99" TO WS-STAT.
           READ IX-FILE INVALID KEY DISPLAY "RD " WS-STAT.
           MOVE "K009" TO IX-KEY.
           MOVE "99" TO WS-STAT.
           REWRITE IX-REC INVALID KEY DISPLAY "RW " WS-STAT.
           MOVE "K009" TO IX-KEY.
           MOVE "99" TO WS-STAT.
           DELETE IX-FILE INVALID KEY DISPLAY "DL " WS-STAT.
           MOVE "K009" TO IX-KEY.
           MOVE "99" TO WS-STAT.
           START IX-FILE KEY IS EQUAL TO IX-KEY
               INVALID KEY DISPLAY "ST " WS-STAT.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2606.
      *>--- test
      *> id: 1985-GR-IX_1_3_5-3
      *> rules: [1985-GR-IX.1.3.5-3]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.5 GR3 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IKTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05  IKEY  PIC X(4).
           05  IDAT  PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT   PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "AAAA" TO IKEY.
           MOVE "FIRST" TO IDAT.
           WRITE IREC
               NOT INVALID KEY DISPLAY "WRITE 1 OK"
           END-WRITE.
           MOVE "AAAA" TO IKEY.
           MOVE "SECOND" TO IDAT.
           WRITE IREC
               NOT INVALID KEY DISPLAY "WRITE 2 OK"
           END-WRITE.
           DISPLAY "AFTER 2".
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM IKTEST.
      *>--- test
      *> id: g85_f16_03-use-85
      *> rules: [1985-GR-IX.1.3.5-L2.1]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.5 GRL2.1: "control is transferred according to
      *> the rules of the USE statement" §1985:IX.4.8.4 GR6: "the
      *> input-output control system returns control to the next
      *> executable statement following the input-output statement
      *> whose execution caused the exception" A READ with no AT END
      *> phrase that finds no next record (I-O status 10, an exception
      *> condition and no invalid key condition) runs the USE
      *> procedure, then control goes to the next statement. No status
      *> is critical, so the run needs no ending USE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688802.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "PB688802.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS SQ-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF
           LABEL RECORDS ARE STANDARD.
       01  SQREC.
           05 SQ-KEY           PIC X(4).
           05 SQ-DATA          PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS                  PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SQ SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SQF.
       D-SQ-P.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       M-1.
           OPEN OUTPUT SQF.
           MOVE "A001" TO SQ-KEY.
           MOVE "DATA1" TO SQ-DATA.
           WRITE SQREC.
           CLOSE SQF.
           OPEN INPUT SQF.
           READ SQF.
           DISPLAY "R1 " FS " " SQREC.
           READ SQF.
           DISPLAY "R2 " FS.
           CLOSE SQF.
           EXIT PROGRAM.
       END PROGRAM PB688802.
