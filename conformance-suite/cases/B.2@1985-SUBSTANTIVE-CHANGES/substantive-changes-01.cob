      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-B_2_1-48
      *> rules: [1985-GR-B.2.1-48]
      *> accept: [85]
      *>---
      *> §1985:B.2.1 GR48 (SUBSTANTIVE CHANGES). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 B.2.1 item 48 / XIV CD FOR I-O: one CD entry serves
      * both input (RECEIVE) and output (SEND). Compile-only: the
      * MCS is the implementor's; acceptance is the witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDFIO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG               PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  CDIO FOR I-O.
       01  CDIO-REC.
           05  CDIO-TERM     PIC X(12).
           05  CDIO-DATE     PIC 9(6).
           05  CDIO-TIME     PIC 9(8).
           05  CDIO-TLEN     PIC 9(4).
           05  CDIO-STKEY    PIC XX.
           05  CDIO-ENDKEY   PIC X.
       PROCEDURE DIVISION.
       P1.
           RECEIVE CDIO MESSAGE INTO MSG.
           MOVE 5 TO CDIO-TLEN.
           SEND CDIO FROM MSG WITH EMI.
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM CDFIO.
      *>--- test
      *> id: 1985-SR-B_2_1-29
      *> rules: [1985-SR-B.2.1-29]
      *> accept: [85]
      *>---
      *> §1985:B.2.1 SR29 (SUBSTANTIVE CHANGES). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 B.2.1 item 29 / VII.2.10.3 SR1: the order of clauses
      * in I-O-CONTROL is immaterial. MULTIPLE FILE TAPE is written
      * before SAME (the format prints SAME first) and RERUN last.
      * Self-checking: expects "IOCORD OK".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOCORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "IOCORD1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "IOCORD2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS F1 F2
           SAME RECORD AREA FOR F1 F2
           RERUN EVERY END OF REEL OF F1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1               PIC X(4).
       FD  F2.
       01  R2               PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "WXYZ" TO R1.
           IF R2 = "WXYZ"
               DISPLAY "IOCORD OK"
           ELSE
               DISPLAY "IOCORD BAD " R2.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM IOCORD.
      *>--- test
      *> id: 1985-SR-B_2_1-97
      *> rules: [1985-SR-B.2.1-97]
      *> accept: [85]
      *>---
      *> §1985:B.2.1 SR97 (SUBSTANTIVE CHANGES). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 B.2.1 item 97: an input/output procedure may GO TO a
      * point outside it, the rest of the Procedure Division may
      * GO TO a point inside it, and INPUT/OUTPUT PROCEDURE may
      * name a paragraph. Self-checking: expects "SRTXFR OK".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTXFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SRTXFR.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR                PIC 9.
       WORKING-STORAGE SECTION.
       01  N                 PIC 9 VALUE 0.
       01  OUT-STR           PIC X(3) VALUE SPACES.
       01  OUT-PTR           PIC 9 VALUE 1.
       01  EOF-SW            PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS IN-PARA
               OUTPUT PROCEDURE IS OUT-PARA.
           IF OUT-STR = "123" AND N = 3
               DISPLAY "SRTXFR OK"
           ELSE
               MOVE N TO N-E
               DISPLAY "SRTXFR BAD " OUT-STR " " N-E.
           EXIT PROGRAM.
       IN-PARA.
           IF N = 0
               MOVE 3 TO SR RELEASE SR
               MOVE 1 TO SR RELEASE SR
               MOVE 1 TO N
               GO TO OUTSIDE-PARA.
           MOVE 2 TO SR. RELEASE SR.
           MOVE 3 TO N.
       OUT-PARA.
           RETURN SF AT END MOVE 1 TO EOF-SW.
           IF EOF-SW = 0
               STRING SR DELIMITED BY SIZE INTO OUT-STR
                   WITH POINTER OUT-PTR
               GO TO OUT-PARA.
       OUTSIDE-PARA.
           GO TO IN-PARA.
       END PROGRAM SRTXFR.
      *>--- test
      *> id: 1985-SR-B_2_1-99
      *> rules: [1985-SR-B.2.1-99]
      *> accept: [85]
      *>---
      *> §1985:B.2.1 SR99 (SUBSTANTIVE CHANGES). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-07.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 B.2.1 item 99 (and VI STRING): the INTO identifier
      * may be a group item. Self-checking: expects "STRGRP OK".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RCV.
           05  RCV-A        PIC X(3).
           05  RCV-B        PIC X(5).
       01  PTR              PIC 99 VALUE 1.
       01  PTR-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "*" TO RCV.
           STRING "AB" "CDE" DELIMITED BY SIZE INTO RCV
               WITH POINTER PTR.
           IF RCV = "ABCDE***" AND RCV-A = "ABC" AND PTR = 6
               DISPLAY "STRGRP OK"
           ELSE
               MOVE PTR TO PTR-E
               DISPLAY "STRGRP BAD " RCV " " PTR-E.
           EXIT PROGRAM.
       END PROGRAM STRGRP.
