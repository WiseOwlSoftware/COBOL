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
      *> main: yes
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
           STOP RUN.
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
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_4_2_4-2
      *> rules: [1985-GR-VIII.4.2.4-2]
      *> accept: [85]
      *> main: yes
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
           STOP RUN.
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
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_4_2_4-5
      *> rules: [1985-GR-VIII.4.2.4-5]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.2.4 GR5 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELDISK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-SAVE PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "HELLO" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE
               AT END DISPLAY "READ FAILED".
           MOVE REL-REC TO WS-SAVE.
           CLOSE REL-FILE.
           DISPLAY WS-SAVE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM RELCLS.
      *>--- test
      *> id: g85_bf18_05-use-85
      *> rules: [1985-GR-VIII.4.2.4-7]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_bf18_05, first leg: "CLOSE FA FRR", FA never opened, ends with the one
      *> critical status of the run, 42 of FA; its USE procedure displays that FRR is still 99 (FA is closed first, §1985:VIII.4.2.4
      *> GR7) and ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> §1985:VIII.4.2.3 SR1 - "The files referenced in the CLOSE
      *> statement need not all have the same organization or access."
      *> Each CLOSE below names relative files in the sequential, random
      *> and dynamic access modes and a sequential file; the program
      *> must translate at 85.
      *> §1985:VIII.4.2.4 GR7 - a CLOSE naming several files is the same
      *> as a separate CLOSE for each, in the order written. A separate
      *> CLOSE updates that file's own I-O status (§1985:VIII.4.2.4 GR3)
      *> and removes that file from the open mode (§1985:VIII.4.2.4
      *> GR6). So each status, set to 99 before the statement, reads 00
      *> after it (§1985:VIII.1.3.4 GRL2.1 item a), and each file can be
      *> OPENed again with 00, never the "OPEN statement is attempted
      *> for a file in the open mode" status 41 (§1985:VIII.1.3.4 GRL2.5
      *> item a). The records read back show each file was closed whole.
      *> Each leg fails if any one named file is skipped: its status
      *> stays 99, or its re-OPEN reports 41, or its record is lost.
      *> The order clause of §1985:VIII.4.2.4 GR7: FA is never opened,
      *> so its CLOSE gets status 42, "A CLOSE statement is attempted
      *> for a file not in the open mode"
      *> (§1985:VIII.1.3.4 GRL2.5 item b). 42 is unsuccessful, so FA's
      *> USE AFTER STANDARD EXCEPTION procedure runs
      *> (§1985:VIII.4.8.4 GR5) and shows the other files' status at
      *> that moment. "CLOSE FA FRR" must close FA first: FRR's status
      *> is still 99 in the procedure. "CLOSE FRD FA" must close FRD
      *> first: its status is already 00. A 4x status is critical, and
      *> the implementor chooses the action only after the USE procedure
      *> has run (§1985:VIII.1.3.4), so the procedure's line is fixed by
      *> the 1985 text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B1805U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FRS ASSIGN TO "G85BF1805A.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT FRR ASSIGN TO "G85BF1805B.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RR-KEY
               FILE STATUS IS ST2.
           SELECT FRD ASSIGN TO "G85BF1805C.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RD-KEY
               FILE STATUS IS ST3.
           SELECT SQ ASSIGN TO "G85BF1805D.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST4.
           SELECT FA ASSIGN TO "G85BF1805F.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STA.
       DATA DIVISION.
       FILE SECTION.
       FD  FRS.
       01  RS-REC PIC X(4).
       FD  FRR.
       01  RR-REC PIC X(4).
       FD  FRD.
       01  RD-REC PIC X(4).
       FD  SQ.
       01  SQ-REC PIC X(4).
       FD  FA.
       01  FA-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  ST4 PIC XX.
       01  STA PIC XX.
       01  RR-KEY PIC 9(4).
       01  RD-KEY PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       FA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       FA-PARA.
           DISPLAY "USE-A " STA
               " FRR=" ST2
               " FRD=" ST3.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT FRS FRR FRD SQ.
           MOVE "AAAA" TO RS-REC.
           WRITE RS-REC INVALID KEY DISPLAY "FRS INVALID".
           MOVE 3 TO RR-KEY.
           MOVE "BBBB" TO RR-REC.
           WRITE RR-REC INVALID KEY DISPLAY "FRR INVALID".
           MOVE 5 TO RD-KEY.
           MOVE "CCCC" TO RD-REC.
           WRITE RD-REC INVALID KEY DISPLAY "FRD INVALID".
           MOVE "DDDD" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "99" TO ST1 ST2 ST3 ST4.
           CLOSE FRD SQ FRS FRR.
           DISPLAY "CLOSE-1 " ST3 " " ST4 " " ST1 " " ST2.
           OPEN INPUT FRS FRR FRD SQ.
           DISPLAY "REOPEN " ST1 " " ST2 " " ST3 " " ST4.
           READ FRS NEXT RECORD AT END DISPLAY "FRS EOF".
           DISPLAY "FRS " RS-REC.
           MOVE 3 TO RR-KEY.
           READ FRR INVALID KEY DISPLAY "FRR MISSING".
           DISPLAY "FRR " RR-REC.
           MOVE 5 TO RD-KEY.
           READ FRD INVALID KEY DISPLAY "FRD MISSING".
           DISPLAY "FRD " RD-REC.
           READ SQ AT END DISPLAY "SQ EOF".
           DISPLAY "SQ " SQ-REC.
           MOVE "99" TO ST1 ST2 ST3 ST4.
           CLOSE SQ FRR FRD FRS.
           DISPLAY "CLOSE-2 " ST4 " " ST2 " " ST3 " " ST1.
           OPEN I-O FRS FRR FRD.
           DISPLAY "REOPEN-2 " ST1 " " ST2 " " ST3.
           CLOSE FRS FRR FRD.
           DISPLAY "CLOSE-3 " ST1 " " ST2 " " ST3.
           OPEN INPUT FRR.
           MOVE "99" TO STA ST2 ST3.
           CLOSE FA FRR.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: g85_bf18_05-use2-85
      *> rules: [1985-GR-VIII.4.2.4-7]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_bf18_05, second leg: "CLOSE FRD FA", FA never opened, ends with the one
      *> critical status of the run, 42 of FA; its USE procedure displays that FRD is already 00 (FRD is closed first,
      *> §1985:VIII.4.2.4 GR7) and ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> §1985:VIII.4.2.3 SR1 - "The files referenced in the CLOSE
      *> statement need not all have the same organization or access."
      *> Each CLOSE below names relative files in the sequential, random
      *> and dynamic access modes and a sequential file; the program
      *> must translate at 85.
      *> §1985:VIII.4.2.4 GR7 - a CLOSE naming several files is the same
      *> as a separate CLOSE for each, in the order written. A separate
      *> CLOSE updates that file's own I-O status (§1985:VIII.4.2.4 GR3)
      *> and removes that file from the open mode (§1985:VIII.4.2.4
      *> GR6). So each status, set to 99 before the statement, reads 00
      *> after it (§1985:VIII.1.3.4 GRL2.1 item a), and each file can be
      *> OPENed again with 00, never the "OPEN statement is attempted
      *> for a file in the open mode" status 41 (§1985:VIII.1.3.4 GRL2.5
      *> item a). The records read back show each file was closed whole.
      *> Each leg fails if any one named file is skipped: its status
      *> stays 99, or its re-OPEN reports 41, or its record is lost.
      *> The order clause of §1985:VIII.4.2.4 GR7: FA is never opened,
      *> so its CLOSE gets status 42, "A CLOSE statement is attempted
      *> for a file not in the open mode"
      *> (§1985:VIII.1.3.4 GRL2.5 item b). 42 is unsuccessful, so FA's
      *> USE AFTER STANDARD EXCEPTION procedure runs
      *> (§1985:VIII.4.8.4 GR5) and shows the other files' status at
      *> that moment. "CLOSE FA FRR" must close FA first: FRR's status
      *> is still 99 in the procedure. "CLOSE FRD FA" must close FRD
      *> first: its status is already 00. A 4x status is critical, and
      *> the implementor chooses the action only after the USE procedure
      *> has run (§1985:VIII.1.3.4), so the procedure's line is fixed by
      *> the 1985 text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B1805V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FRS ASSIGN TO "G85BF1805A.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT FRR ASSIGN TO "G85BF1805B.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RR-KEY
               FILE STATUS IS ST2.
           SELECT FRD ASSIGN TO "G85BF1805C.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RD-KEY
               FILE STATUS IS ST3.
           SELECT SQ ASSIGN TO "G85BF1805D.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST4.
           SELECT FA ASSIGN TO "G85BF1805F.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STA.
       DATA DIVISION.
       FILE SECTION.
       FD  FRS.
       01  RS-REC PIC X(4).
       FD  FRR.
       01  RR-REC PIC X(4).
       FD  FRD.
       01  RD-REC PIC X(4).
       FD  SQ.
       01  SQ-REC PIC X(4).
       FD  FA.
       01  FA-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  ST4 PIC XX.
       01  STA PIC XX.
       01  RR-KEY PIC 9(4).
       01  RD-KEY PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       FA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       FA-PARA.
           DISPLAY "USE-A " STA
               " FRR=" ST2
               " FRD=" ST3.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT FRS FRR FRD SQ.
           MOVE "AAAA" TO RS-REC.
           WRITE RS-REC INVALID KEY DISPLAY "FRS INVALID".
           MOVE 3 TO RR-KEY.
           MOVE "BBBB" TO RR-REC.
           WRITE RR-REC INVALID KEY DISPLAY "FRR INVALID".
           MOVE 5 TO RD-KEY.
           MOVE "CCCC" TO RD-REC.
           WRITE RD-REC INVALID KEY DISPLAY "FRD INVALID".
           MOVE "DDDD" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "99" TO ST1 ST2 ST3 ST4.
           CLOSE FRD SQ FRS FRR.
           DISPLAY "CLOSE-1 " ST3 " " ST4 " " ST1 " " ST2.
           OPEN INPUT FRS FRR FRD SQ.
           DISPLAY "REOPEN " ST1 " " ST2 " " ST3 " " ST4.
           READ FRS NEXT RECORD AT END DISPLAY "FRS EOF".
           DISPLAY "FRS " RS-REC.
           MOVE 3 TO RR-KEY.
           READ FRR INVALID KEY DISPLAY "FRR MISSING".
           DISPLAY "FRR " RR-REC.
           MOVE 5 TO RD-KEY.
           READ FRD INVALID KEY DISPLAY "FRD MISSING".
           DISPLAY "FRD " RD-REC.
           READ SQ AT END DISPLAY "SQ EOF".
           DISPLAY "SQ " SQ-REC.
           MOVE "99" TO ST1 ST2 ST3 ST4.
           CLOSE SQ FRR FRD FRS.
           DISPLAY "CLOSE-2 " ST4 " " ST2 " " ST3 " " ST1.
           OPEN I-O FRS FRR FRD.
           DISPLAY "REOPEN-2 " ST1 " " ST2 " " ST3.
           CLOSE FRS FRR FRD.
           DISPLAY "CLOSE-3 " ST1 " " ST2 " " ST3.
           OPEN INPUT FRD.
           MOVE "99" TO STA ST2 ST3.
           CLOSE FRD FA.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VIII_4_2_3-1
      *> rules: [1985-SR-VIII.4.2.3-1]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.2.3 SR1 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSMIX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQFILE
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  SEQ-REC PIC X(10).
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       77  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE REL-FILE.
           MOVE "SEQREC" TO SEQ-REC.
           WRITE SEQ-REC.
           MOVE 1 TO REL-KEY.
           MOVE "RELREC" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "BADKEY".
           CLOSE SEQ-FILE REL-FILE.
           DISPLAY "CLOSED".
           EXIT PROGRAM.
       END PROGRAM CLSMIX.
      *>--- test
      *> id: g85_bf18_05
      *> rules: [1985-SR-VIII.4.2.3-1, 1985-GR-VIII.4.2.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.2.3 SR1 - "The files referenced in the CLOSE
      *> statement need not all have the same organization or access."
      *> Each CLOSE below names relative files in the sequential, random
      *> and dynamic access modes and a sequential file; the program
      *> must translate at 85.
      *> §1985:VIII.4.2.4 GR7 - a CLOSE naming several files is the same
      *> as a separate CLOSE for each, in the order written. A separate
      *> CLOSE updates that file's own I-O status (§1985:VIII.4.2.4 GR3)
      *> and removes that file from the open mode (§1985:VIII.4.2.4
      *> GR6). So each status, set to 99 before the statement, reads 00
      *> after it (§1985:VIII.1.3.4 GRL2.1 item a), and each file can be
      *> OPENed again with 00, never the "OPEN statement is attempted
      *> for a file in the open mode" status 41 (§1985:VIII.1.3.4 GRL2.5
      *> item a). The records read back show each file was closed whole.
      *> Each leg fails if any one named file is skipped: its status
      *> stays 99, or its re-OPEN reports 41, or its record is lost.
      *> The order clause of §1985:VIII.4.2.4 GR7: FA is never opened,
      *> so its CLOSE gets status 42, "A CLOSE statement is attempted
      *> for a file not in the open mode"
      *> (§1985:VIII.1.3.4 GRL2.5 item b). 42 is unsuccessful, so FA's
      *> USE AFTER STANDARD EXCEPTION procedure runs
      *> (§1985:VIII.4.8.4 GR5) and shows the other files' status at
      *> that moment. "CLOSE FA FRR" must close FA first: FRR's status
      *> is still 99 in the procedure. "CLOSE FRD FA" must close FRD
      *> first: its status is already 00. A 4x status is critical, and
      *> the implementor chooses the action only after the USE procedure
      *> has run (§1985:VIII.1.3.4), so the procedure's line is fixed by
      *> the 1985 text. Reaching the second leg relies on WiseOwl
      *> COBOL's choice to continue with the next statement
      *> (docs/conformance/3.5), and the second leg closes a different
      *> file so that nothing in it depends on how the first CLOSE
      *> ended.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1805.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FRS ASSIGN TO "G85BF1805A.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT FRR ASSIGN TO "G85BF1805B.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RR-KEY
               FILE STATUS IS ST2.
           SELECT FRD ASSIGN TO "G85BF1805C.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RD-KEY
               FILE STATUS IS ST3.
           SELECT SQ ASSIGN TO "G85BF1805D.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST4.
           SELECT FA ASSIGN TO "G85BF1805F.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STA.
       DATA DIVISION.
       FILE SECTION.
       FD  FRS.
       01  RS-REC PIC X(4).
       FD  FRR.
       01  RR-REC PIC X(4).
       FD  FRD.
       01  RD-REC PIC X(4).
       FD  SQ.
       01  SQ-REC PIC X(4).
       FD  FA.
       01  FA-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  ST4 PIC XX.
       01  STA PIC XX.
       01  RR-KEY PIC 9(4).
       01  RD-KEY PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       FA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       FA-PARA.
           DISPLAY "USE-A " STA
               " FRR=" ST2
               " FRD=" ST3.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT FRS FRR FRD SQ.
           MOVE "AAAA" TO RS-REC.
           WRITE RS-REC INVALID KEY DISPLAY "FRS INVALID".
           MOVE 3 TO RR-KEY.
           MOVE "BBBB" TO RR-REC.
           WRITE RR-REC INVALID KEY DISPLAY "FRR INVALID".
           MOVE 5 TO RD-KEY.
           MOVE "CCCC" TO RD-REC.
           WRITE RD-REC INVALID KEY DISPLAY "FRD INVALID".
           MOVE "DDDD" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "99" TO ST1 ST2 ST3 ST4.
           CLOSE FRD SQ FRS FRR.
           DISPLAY "CLOSE-1 " ST3 " " ST4 " " ST1 " " ST2.
           OPEN INPUT FRS FRR FRD SQ.
           DISPLAY "REOPEN " ST1 " " ST2 " " ST3 " " ST4.
           READ FRS NEXT RECORD AT END DISPLAY "FRS EOF".
           DISPLAY "FRS " RS-REC.
           MOVE 3 TO RR-KEY.
           READ FRR INVALID KEY DISPLAY "FRR MISSING".
           DISPLAY "FRR " RR-REC.
           MOVE 5 TO RD-KEY.
           READ FRD INVALID KEY DISPLAY "FRD MISSING".
           DISPLAY "FRD " RD-REC.
           READ SQ AT END DISPLAY "SQ EOF".
           DISPLAY "SQ " SQ-REC.
           MOVE "99" TO ST1 ST2 ST3 ST4.
           CLOSE SQ FRR FRD FRS.
           DISPLAY "CLOSE-2 " ST4 " " ST2 " " ST3 " " ST1.
           OPEN I-O FRS FRR FRD.
           DISPLAY "REOPEN-2 " ST1 " " ST2 " " ST3.
           CLOSE FRS FRR FRD.
           DISPLAY "CLOSE-3 " ST1 " " ST2 " " ST3.
           OPEN INPUT FRR.
           OPEN INPUT FRD.
           MOVE "99" TO STA ST2 ST3.
           CLOSE FA FRR.
           MOVE "99" TO STA ST2 ST3.
           CLOSE FRD FA.
           EXIT PROGRAM.
       END PROGRAM G85BF1805.
