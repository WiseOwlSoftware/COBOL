      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VIII_4_9_4-4
      *> rules: [1985-GR-VIII.4.9.4-4]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.9.4 GR4 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELWR.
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
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-DATA PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           WRITE REL-REC FROM WS-DATA
               INVALID KEY DISPLAY "INVALID KEY".
           DISPLAY WS-DATA.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RELWR.
      *>--- test
      *> id: g85_f22_06
      *> rules: [1985-GR-VIII.4.9.4-7]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.9.4 GR7 - WRITE releases a logical record to
      *> the operating system: records written at relative record
      *> numbers 3 and 1 are read back by key and then in
      *> sequential order 1, 3. A leg fails if a record is lost or
      *> placed at the wrong relative record number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2206.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G85F2206.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LABEL RECORDS ARE STANDARD.
       01  R PIC X(5).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       01  FS PIC XX.
       01  RK-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE 3 TO RK.
           MOVE "THREE" TO R.
           WRITE R INVALID KEY DISPLAY "INVALID 3".
           DISPLAY "WRITE 3 " FS.
           MOVE 1 TO RK.
           MOVE "ONE" TO R.
           WRITE R INVALID KEY DISPLAY "INVALID 1".
           DISPLAY "WRITE 1 " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE 3 TO RK.
           READ F INVALID KEY DISPLAY "NO 3".
           DISPLAY "KEY 3 " R.
           MOVE 1 TO RK.
           READ F INVALID KEY DISPLAY "NO 1".
           DISPLAY "KEY 1 " R.
           CLOSE F.
           OPEN INPUT F.
       P2.
           READ F NEXT RECORD AT END GO TO P3.
           MOVE RK TO RK-E
           DISPLAY "SEQ " RK-E " " R.
           GO TO P2.
       P3.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM G85F2206.
      *>--- test
      *> id: pb6888-rel-write-size-large-85
      *> rules: [1985-GR-VIII.4.9.4-8]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of pb1190_varying_advancing_bounds for a relative file. §1985:VIII.4.9.4 GR8: "The number of
      *> character positions in the record referenced by record-name-1 must not be larger than the largest or smaller than the
      *> smallest number of character positions allowed by the RECORD IS VARYING clause" ... "the execution of the WRITE statement is
      *> unsuccessful, the WRITE operation does not take place, the content of the record area ... is unaffected" (the status is a 4x
      *> one, §1985:VIII.1.3.4). VL = 5 is inside the 3 to 8 bounds, so the first WRITE succeeds (00). VL = 9 is larger than the largest, 8, so the second
      *> is unsuccessful with 44, the one critical status of the run, shown by the USE procedure of RV with the record area
      *> unchanged; the procedure ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888WL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RV ASSIGN TO "pb6888ws.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RV
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON VL.
       01  VR PIC X(8).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  VL PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RV-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RV.
       RV-ERR-P.
           DISPLAY "USE FS=" FS " REC=" VR.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RV
           MOVE ALL "X" TO VR
           MOVE 5 TO VL
           WRITE VR
           DISPLAY "VL5=" FS
           MOVE 9 TO VL
           WRITE VR
           DISPLAY "NOT REACHED"
           STOP RUN.
      *>--- test
      *> id: pb6888-rel-write-size-small-85
      *> rules: [1985-GR-VIII.4.9.4-8]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of pb1190_varying_advancing_bounds for a relative file. §1985:VIII.4.9.4 GR8: "The number of
      *> character positions in the record referenced by record-name-1 must not be larger than the largest or smaller than the
      *> smallest number of character positions allowed by the RECORD IS VARYING clause" ... "the execution of the WRITE statement is
      *> unsuccessful, the WRITE operation does not take place, the content of the record area ... is unaffected" (the status is a 4x
      *> one, §1985:VIII.1.3.4). VL = 5 is inside the 3 to 8 bounds, so the first WRITE succeeds (00). VL = 2 is smaller than the smallest, 3, so the second
      *> is unsuccessful with 44, the one critical status of the run, shown by the USE procedure of RV with the record area
      *> unchanged; the procedure ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888WM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RV ASSIGN TO "pb6888ws.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RV
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON VL.
       01  VR PIC X(8).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  VL PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RV-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RV.
       RV-ERR-P.
           DISPLAY "USE FS=" FS " REC=" VR.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RV
           MOVE ALL "X" TO VR
           MOVE 5 TO VL
           WRITE VR
           DISPLAY "VL5=" FS
           MOVE 2 TO VL
           WRITE VR
           DISPLAY "NOT REACHED"
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_4_9_4-9
      *> rules: [1985-GR-VIII.4.9.4-9]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.4.9.4 GR9 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NIKTEST.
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
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       77  WS-KEY  PIC 9(4).
       77  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "RECORD-ONE" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "OK " WS-STAT
           END-WRITE.
           WRITE REL-REC
               INVALID KEY DISPLAY "INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "OK " WS-STAT
           END-WRITE.
           MOVE 2 TO WS-KEY.
           WRITE REL-REC
               INVALID KEY DISPLAY "INVALID " WS-STAT
           END-WRITE.
           DISPLAY "THIRD " WS-STAT.
           WRITE REL-REC
               NOT INVALID KEY DISPLAY "OK " WS-STAT
           END-WRITE.
           DISPLAY "FOURTH " WS-STAT.
           MOVE 3 TO WS-KEY.
           WRITE REL-REC
               NOT INVALID KEY DISPLAY "OK " WS-STAT
           END-WRITE.
           WRITE REL-REC.
           DISPLAY "SIXTH " WS-STAT.
           CLOSE REL-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf26_05
      *> rules: [1985-GR-VIII.4.9.4-9, 1985-GR-VIII.4.9.4-15]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.4.9.4 GR9 - control after a relative WRITE follows
      *> the INVALID KEY / NOT INVALID KEY phrases (§1985:VIII.1.3.5):
      *> success takes NOT INVALID KEY (W1 OK), the invalid key takes
      *> INVALID KEY and skips NOT INVALID KEY and the USE procedure
      *> (W2 INV), with no INVALID KEY phrase the USE procedure runs
      *> and NOT INVALID KEY is ignored (USE 22, AFTER W3), and with no
      *> phrase a success falls through (AFTER W4 00).
      *> §1985:VIII.4.9.4 GR15 - the WRITE of an existing record number
      *> is unsuccessful: the record area is unaffected (AREA BBB-01),
      *> the I-O status is 22 (§1985:VIII.1.3.4, I-O Status = 22) and
      *> the file keeps the first record (RD1 AAA-01).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2605.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "bf2605.dat"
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
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "AAA-01" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "W1 INV " WS-STAT
               NOT INVALID KEY DISPLAY "W1 OK " WS-STAT
           END-WRITE.
           MOVE "BBB-01" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "W2 INV " WS-STAT
               NOT INVALID KEY DISPLAY "W2 OK " WS-STAT
           END-WRITE.
           DISPLAY "AREA " REL-REC.
           WRITE REL-REC
               NOT INVALID KEY DISPLAY "W3 OK " WS-STAT
           END-WRITE.
           DISPLAY "AFTER W3 " WS-STAT.
           MOVE 2 TO WS-KEY.
           MOVE "CCC-02" TO REL-REC.
           WRITE REL-REC.
           DISPLAY "AFTER W4 " WS-STAT.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           READ REL-FILE.
           DISPLAY "RD1 " REL-REC.
           CLOSE REL-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VIII_4_9_3-1
      *> rules: [1985-SR-VIII.4.9.3-1]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.9.3 SR1 (THE WRITE STATEMENT). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RELWR.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT REL-FILE ASSIGN TO RELFILE
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS SEQUENTIAL.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  REL-FILE
001200     LABEL RECORDS ARE STANDARD.
001300 01  REL-REC PIC X(10).
001400 WORKING-STORAGE SECTION.
001500 01  WS-REC PIC X(10) VALUE "ABCDEFGHIJ".
001600 PROCEDURE DIVISION.
001700 MAIN-PARA.
001800     OPEN OUTPUT REL-FILE.
001900     WRITE REL-REC FROM REL-REC INVALID KEY DISPLAY "BAD".
002000     CLOSE REL-FILE.
002100     STOP RUN.
      *>--- test
      *> id: pb6752-rel-write-rewrite-status
      *> rules: [1985-SR-VIII.4.9.3-2, 1985-SR-VIII.4.6.3-2]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6752 - a contained program WRITEs and REWRITEs a
      *> global-name record of a RELATIVE file (FD without GLOBAL)
      *> whose RELATIVE KEY RK and FILE STATUS XST are the container's
      *> ordinary items. §1985:VIII.4.9.3 SR2 and §1985:VIII.4.6.3 SR2
      *> ask only that record-name-1 be a logical record of the file;
      *> §1985:X.4.6.4 GR2 lets the contained program reference it.
      *> Expected, by the rules: WRITE at key 1 and key 2 -> 00; WRITE
      *> at key 1 again (record already present) -> 22 and INVALID KEY
      *> runs; REWRITE of the record last read (key 2) -> 00.
      *> Each leg fails if the compiler crashes (no place for RK or
      *> XST) or the status of the contained statement is not stored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "pb6752r.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK
               FILE STATUS IS XST.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  XST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       01  RK  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE 1 TO RK.
           MOVE "ONE     " TO STAGE.
           CALL "PB6752RW".
           DISPLAY "W1 " XST.
           MOVE 2 TO RK.
           MOVE "TWO     " TO STAGE.
           CALL "PB6752RW".
           DISPLAY "W2 " XST.
           MOVE 1 TO RK.
           MOVE "AGAIN   " TO STAGE.
           CALL "PB6752RW".
           DISPLAY "W3 " XST.
           CLOSE XF.
           OPEN I-O XF.
           MOVE 2 TO RK.
           READ XF INVALID KEY DISPLAY "INV".
           CALL "PB6752RR".
           DISPLAY "R1 " XST.
           MOVE 1 TO RK.
           READ XF INVALID KEY DISPLAY "INV".
           DISPLAY "[" XREC "]".
           MOVE 2 TO RK.
           READ XF INVALID KEY DISPLAY "INV".
           DISPLAY "[" XREC "]".
           CLOSE XF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752RW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO XREC.
           WRITE XREC INVALID KEY DISPLAY "WINV".
           EXIT PROGRAM.
       END PROGRAM PB6752RW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752RR.
       PROCEDURE DIVISION.
       RW-PARA.
           MOVE "CHANGED " TO XREC.
           REWRITE XREC INVALID KEY DISPLAY "RINV".
           EXIT PROGRAM.
       END PROGRAM PB6752RR.
       END PROGRAM PB6752R.
      *>--- test
      *> id: 1985-SR-VIII_4_9_3-3
      *> rules: [1985-SR-VIII.4.9.3-3]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.9.3 SR3 (THE WRITE STATEMENT). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6826 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELWR.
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
       01  REL-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "ABC" TO REL-REC.
           WRITE REL-REC.
           CLOSE REL-FILE.
           STOP RUN.
