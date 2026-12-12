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
