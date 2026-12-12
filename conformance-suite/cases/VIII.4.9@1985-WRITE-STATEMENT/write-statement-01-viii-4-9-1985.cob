      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_4_9_2
      *> rules: [1985-FMT-VIII.4.9.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.9.2 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELDATA
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-DATA PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           WRITE REL-REC FROM WS-DATA
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "WRITTEN"
           END-WRITE.
           CLOSE REL-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM RELWR.
      *>--- test
      *> id: 1985-GR-VIII_4_9_4-1
      *> rules: [1985-GR-VIII.4.9.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.4.9.4 GR1 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELWRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO RELDISK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKEY
               FILE STATUS IS FSTAT.
           SELECT SFILE ASSIGN TO RELSEQ
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SSTAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       77  RKEY PIC 9(4).
       77  FSTAT PIC XX.
       77  SSTAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RFILE.
       ERR-PARA.
           DISPLAY "USE " FSTAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE 1 TO RKEY.
           MOVE "RECORD-ONE" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "OUTPUT WRITE FAILED".
           IF FSTAT = "00" DISPLAY "OUTPUT WRITE OK".
           CLOSE RFILE.
           OPEN I-O RFILE.
           MOVE 2 TO RKEY.
           MOVE "RECORD-TWO" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "I-O WRITE FAILED".
           IF FSTAT = "00" DISPLAY "I-O WRITE OK".
           CLOSE RFILE.
           OPEN OUTPUT SFILE.
           MOVE "SEQ-ONE" TO SREC.
           WRITE SREC INVALID KEY DISPLAY "SEQ WRITE FAILED".
           CLOSE SFILE.
           OPEN EXTEND SFILE.
           MOVE "SEQ-TWO" TO SREC.
           WRITE SREC INVALID KEY DISPLAY "EXTEND WRITE FAILED".
           IF SSTAT = "00" DISPLAY "EXTEND WRITE OK".
           CLOSE SFILE.
           OPEN INPUT RFILE.
           MOVE 3 TO RKEY.
           MOVE "RECORD-3RD" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "INVALID KEY".
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_4_9_4-10
      *> rules: [1985-GR-VIII.4.9.4-10]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.4.9.4 GR10 (THE WRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDWRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO REL-KEY.
           MOVE "FIRST" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "DUP"
           END-WRITE
           DISPLAY "AFTER 1".
           MOVE "SECOND" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "DUP"
           END-WRITE
           DISPLAY "AFTER 2".
           CLOSE REL-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_bf02_06
      *> rules: [1985-GR-VIII.4.9.4-10]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.4.9.4 GR10 - END-WRITE ends a relative-file WRITE: the
      *> DISPLAY after it runs after NOT INVALID KEY ran (A) and after
      *> INVALID KEY ran (B, relative record 1 already exists:
      *> §1985:VIII.4.9.4 GR14a), and inside an IF the statement after
      *> END-WRITE belongs to the IF and ELSE pairs with the IF (C).
      *> Without the scope end, B-AFTER would be part of the INVALID KEY
      *> imperative and C-IN-IF part of it too; a missing line fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0206.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WR-FILE ASSIGN TO BF02REL
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WR-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  WR-FILE
           LABEL RECORDS ARE STANDARD.
       01  WR-REC.
           05  WR-DATA  PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-FLAG  PIC X VALUE "Y".
       01  WR-KEY   PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WR-FILE.
           MOVE 1 TO WR-KEY.
           MOVE "FIRST" TO WR-DATA.
           WRITE WR-REC
               INVALID KEY DISPLAY "A-INVALID"
               NOT INVALID KEY DISPLAY "A-WRITTEN"
           END-WRITE
           DISPLAY "A-AFTER".
           MOVE "AGAIN" TO WR-DATA.
           WRITE WR-REC
               INVALID KEY DISPLAY "B-INVALID"
               NOT INVALID KEY DISPLAY "B-WRITTEN"
           END-WRITE
           DISPLAY "B-AFTER".
           MOVE 2 TO WR-KEY.
           MOVE "SECOND" TO WR-DATA.
           IF WS-FLAG = "Y"
               WRITE WR-REC
                   INVALID KEY DISPLAY "C-INVALID"
               END-WRITE
               DISPLAY "C-IN-IF"
           ELSE
               DISPLAY "C-ELSE"
           END-IF
           DISPLAY "C-END".
           CLOSE WR-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_4_9_4-11
      *> rules: [1985-GR-VIII.4.9.4-11]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.4.9.4 GR11 (THE WRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WR11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-A ASSIGN TO "r85wr11a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK-SA
               FILE STATUS IS FS.
           SELECT RND-A ASSIGN TO "r85wr11a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK-RA
               FILE STATUS IS FS.
           SELECT RND-B ASSIGN TO "r85wr11b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK-RB
               FILE STATUS IS FS.
           SELECT SEQ-B ASSIGN TO "r85wr11b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK-SB
               FILE STATUS IS FS.
           SELECT DYN-C ASSIGN TO "r85wr11c.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK-DC
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-A.
       01  SA-REC PIC X(4).
       FD  RND-A.
       01  RA-REC PIC X(4).
       FD  RND-B.
       01  RB-REC PIC X(4).
       FD  SEQ-B.
       01  SB-REC PIC X(4).
       FD  DYN-C.
       01  DC-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK-SA PIC 9(4).
       01  RK-RA PIC 9(4).
       01  RK-RB PIC 9(4).
       01  RK-SB PIC 9(4).
       01  RK-DC PIC 9(4).
       01  RK-SA-E PIC ZZZ9.
       01  RK-RB-E PIC ZZZ9.
       01  RK-SB-E PIC ZZZ9.
       01  RK-DC-E PIC ZZZ9.
       PROCEDURE DIVISION.
       SEQ-OUT.
           OPEN OUTPUT SEQ-A.
           MOVE 7 TO RK-SA.
           MOVE "AAAA" TO SA-REC.
           WRITE SA-REC INVALID KEY DISPLAY "A1 INVALID KEY".
           MOVE RK-SA TO RK-SA-E
           DISPLAY "A1 " FS " " RK-SA-E.
           MOVE 7 TO RK-SA.
           MOVE "BBBB" TO SA-REC.
           WRITE SA-REC INVALID KEY DISPLAY "A2 INVALID KEY".
           MOVE RK-SA TO RK-SA-E
           DISPLAY "A2 " FS " " RK-SA-E.
           MOVE 7 TO RK-SA.
           MOVE "CCCC" TO SA-REC.
           WRITE SA-REC INVALID KEY DISPLAY "A3 INVALID KEY".
           MOVE RK-SA TO RK-SA-E
           DISPLAY "A3 " FS " " RK-SA-E.
           CLOSE SEQ-A.
       SEQ-CHECK.
           OPEN INPUT RND-A.
           MOVE 2 TO RK-RA.
           READ RND-A RECORD INVALID KEY DISPLAY "B2 INVALID KEY".
           DISPLAY "B2 " FS " " RA-REC.
           MOVE 1 TO RK-RA.
           READ RND-A RECORD INVALID KEY DISPLAY "B1 INVALID KEY".
           DISPLAY "B1 " FS " " RA-REC.
           MOVE 3 TO RK-RA.
           READ RND-A RECORD INVALID KEY DISPLAY "B3 INVALID KEY".
           DISPLAY "B3 " FS " " RA-REC.
           MOVE 4 TO RK-RA.
           READ RND-A RECORD INVALID KEY DISPLAY "B4 INVALID KEY " FS.
           MOVE 7 TO RK-RA.
           READ RND-A RECORD INVALID KEY DISPLAY "B7 INVALID KEY " FS.
           CLOSE RND-A.
       RND-OUT.
           OPEN OUTPUT RND-B.
           MOVE 5 TO RK-RB.
           MOVE "R5R5" TO RB-REC.
           WRITE RB-REC INVALID KEY DISPLAY "C5 INVALID KEY".
           MOVE RK-RB TO RK-RB-E
           DISPLAY "C5 " FS " " RK-RB-E.
           MOVE 2 TO RK-RB.
           MOVE "R2R2" TO RB-REC.
           WRITE RB-REC INVALID KEY DISPLAY "C2 INVALID KEY".
           MOVE RK-RB TO RK-RB-E
           DISPLAY "C2 " FS " " RK-RB-E.
           CLOSE RND-B.
       RND-CHECK.
           OPEN INPUT SEQ-B.
           MOVE 9999 TO RK-SB.
           READ SEQ-B RECORD AT END DISPLAY "D1 AT END".
           MOVE RK-SB TO RK-SB-E
           DISPLAY "D1 " RK-SB-E " " SB-REC.
           MOVE 9999 TO RK-SB.
           READ SEQ-B RECORD AT END DISPLAY "D2 AT END".
           MOVE RK-SB TO RK-SB-E
           DISPLAY "D2 " RK-SB-E " " SB-REC.
           READ SEQ-B RECORD AT END DISPLAY "D3 AT END".
           CLOSE SEQ-B.
       DYN-OUT.
           OPEN OUTPUT DYN-C.
           MOVE 6 TO RK-DC.
           MOVE "D6D6" TO DC-REC.
           WRITE DC-REC INVALID KEY DISPLAY "E6 INVALID KEY".
           MOVE RK-DC TO RK-DC-E
           DISPLAY "E6 " FS " " RK-DC-E.
           MOVE 3 TO RK-DC.
           MOVE "D3D3" TO DC-REC.
           WRITE DC-REC INVALID KEY DISPLAY "E3 INVALID KEY".
           MOVE RK-DC TO RK-DC-E
           DISPLAY "E3 " FS " " RK-DC-E.
           CLOSE DYN-C.
       DYN-CHECK.
           OPEN INPUT DYN-C.
           MOVE 9999 TO RK-DC.
           READ DYN-C NEXT RECORD AT END DISPLAY "F1 AT END".
           MOVE RK-DC TO RK-DC-E
           DISPLAY "F1 " RK-DC-E " " DC-REC.
           MOVE 9999 TO RK-DC.
           READ DYN-C NEXT RECORD AT END DISPLAY "F2 AT END".
           MOVE RK-DC TO RK-DC-E
           DISPLAY "F2 " RK-DC-E " " DC-REC.
           READ DYN-C NEXT RECORD AT END DISPLAY "F3 AT END".
           MOVE 6 TO RK-DC.
           READ DYN-C RECORD INVALID KEY DISPLAY "F6 INVALID KEY".
           DISPLAY "F6 " FS " " DC-REC.
           CLOSE DYN-C.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_4_9_4-12
      *> rules: [1985-GR-VIII.4.9.4-12]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.4.9.4 GR12 (THE WRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WR12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RND-F ASSIGN TO "r85wr12.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK-R
               FILE STATUS IS FS.
           SELECT SEQ-F ASSIGN TO "r85wr12.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK-S
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RND-F.
       01  RN-REC PIC X(4).
       FD  SEQ-F.
       01  SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK-R PIC 9(4).
       01  RK-S PIC 9(4).
       01  RK-S-E PIC ZZZ9.
       PROCEDURE DIVISION.
       BUILD-1.
           OPEN OUTPUT RND-F.
           MOVE 2 TO RK-R.
           MOVE "R2R2" TO RN-REC.
           WRITE RN-REC INVALID KEY DISPLAY "W2 INVALID KEY".
           MOVE 5 TO RK-R.
           MOVE "R5R5" TO RN-REC.
           WRITE RN-REC INVALID KEY DISPLAY "W5 INVALID KEY".
           CLOSE RND-F.
       EXTEND-1.
           OPEN EXTEND SEQ-F.
           DISPLAY "X0 " FS.
           MOVE 1 TO RK-S.
           MOVE "E6E6" TO SQ-REC.
           WRITE SQ-REC INVALID KEY DISPLAY "X1 INVALID KEY".
           MOVE RK-S TO RK-S-E
           DISPLAY "X1 " FS " " RK-S-E.
           MOVE 1 TO RK-S.
           MOVE "E7E7" TO SQ-REC.
           WRITE SQ-REC INVALID KEY DISPLAY "X2 INVALID KEY".
           MOVE RK-S TO RK-S-E
           DISPLAY "X2 " FS " " RK-S-E.
           CLOSE SEQ-F.
       CHECK-1.
           OPEN I-O RND-F.
           MOVE 6 TO RK-R.
           READ RND-F RECORD INVALID KEY DISPLAY "Y6 INVALID KEY".
           DISPLAY "Y6 " FS " " RN-REC.
           MOVE 7 TO RK-R.
           READ RND-F RECORD INVALID KEY DISPLAY "Y7 INVALID KEY".
           DISPLAY "Y7 " FS " " RN-REC.
           MOVE 1 TO RK-R.
           READ RND-F RECORD INVALID KEY DISPLAY "Y1 INVALID KEY " FS.
           MOVE 3 TO RK-R.
           READ RND-F RECORD INVALID KEY DISPLAY "Y3 INVALID KEY " FS.
           MOVE 8 TO RK-R.
           READ RND-F RECORD INVALID KEY DISPLAY "Y8 INVALID KEY " FS.
           MOVE 7 TO RK-R.
           DELETE RND-F RECORD INVALID KEY DISPLAY "Z7 INVALID KEY".
           DISPLAY "Z7 " FS.
           MOVE 6 TO RK-R.
           DELETE RND-F RECORD INVALID KEY DISPLAY "Z6 INVALID KEY".
           DISPLAY "Z6 " FS.
           CLOSE RND-F.
       EXTEND-2.
           OPEN EXTEND SEQ-F.
           MOVE 1 TO RK-S.
           MOVE "N6N6" TO SQ-REC.
           WRITE SQ-REC INVALID KEY DISPLAY "X3 INVALID KEY".
           MOVE RK-S TO RK-S-E
           DISPLAY "X3 " FS " " RK-S-E.
           CLOSE SEQ-F.
       CHECK-2.
           OPEN INPUT SEQ-F.
           MOVE 9999 TO RK-S.
           READ SEQ-F RECORD AT END DISPLAY "S1 AT END".
           MOVE RK-S TO RK-S-E
           DISPLAY "S1 " RK-S-E " " SQ-REC.
           MOVE 9999 TO RK-S.
           READ SEQ-F RECORD AT END DISPLAY "S2 AT END".
           MOVE RK-S TO RK-S-E
           DISPLAY "S2 " RK-S-E " " SQ-REC.
           MOVE 9999 TO RK-S.
           READ SEQ-F RECORD AT END DISPLAY "S3 AT END".
           MOVE RK-S TO RK-S-E
           DISPLAY "S3 " RK-S-E " " SQ-REC.
           READ SEQ-F RECORD AT END DISPLAY "S4 AT END".
           CLOSE SEQ-F.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_4_9_4-14
      *> rules: [1985-GR-VIII.4.9.4-14]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.4.9.4 GR14 (THE WRITE STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WR14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-F ASSIGN TO "r85wr14.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK-1
               FILE STATUS IS FS.
           SELECT RND-F ASSIGN TO "r85wr14.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK-R
               FILE STATUS IS FS.
           SELECT DYN-F ASSIGN TO "r85wr14.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK-D
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-F.
       01  SQ-REC PIC X(4).
       FD  RND-F.
       01  RN-REC PIC X(4).
       FD  DYN-F.
       01  DY-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK-1 PIC 9.
       01  RK-R PIC 9(4).
       01  RK-D PIC 9(4).
       01  WS-N PIC 9(4) VALUE 0.
       01  RK-1-E PIC X.
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       SEQ-PART.
           OPEN OUTPUT SEQ-F.
           PERFORM WRITE-ONE 9 TIMES.
           MOVE RK-1 TO RK-1-E
           DISPLAY "C9 " FS " " RK-1-E.
           MOVE "TENT" TO SQ-REC.
           MOVE "XX" TO FS.
           WRITE SQ-REC
               INVALID KEY
               DISPLAY "C10 INVALID KEY " FS
               NOT INVALID KEY
               DISPLAY "C10 NOT INVALID KEY " FS
           END-WRITE.
           DISPLAY "C10 REC " SQ-REC.
           CLOSE SEQ-F.
       RND-PART.
           OPEN I-O RND-F.
           MOVE 10 TO RK-R.
           READ RND-F RECORD INVALID KEY
           DISPLAY "A10 INVALID KEY " FS.
           MOVE 3 TO RK-R.
           MOVE "DUPL" TO RN-REC.
           MOVE "XX" TO FS.
           WRITE RN-REC
               INVALID KEY
               DISPLAY "A3 INVALID KEY " FS
               NOT INVALID KEY
               DISPLAY "A3 NOT INVALID KEY " FS
           END-WRITE.
           DISPLAY "A3 REC " RN-REC.
           READ RND-F RECORD INVALID KEY
           DISPLAY "A3 READ INVALID KEY".
           DISPLAY "A3 READ " FS " " RN-REC.
           MOVE 10 TO RK-R.
           MOVE "NEW1" TO RN-REC.
           MOVE "XX" TO FS.
           WRITE RN-REC
               INVALID KEY
               DISPLAY "A10 INVALID KEY " FS
               NOT INVALID KEY
               DISPLAY "A10 NOT INVALID KEY " FS
           END-WRITE.
           CLOSE RND-F.
       DYN-PART.
           OPEN I-O DYN-F.
           MOVE 10 TO RK-D.
           MOVE "DUP2" TO DY-REC.
           MOVE "XX" TO FS.
           WRITE DY-REC
               INVALID KEY
               DISPLAY "D10 INVALID KEY " FS
               NOT INVALID KEY
               DISPLAY "D10 NOT INVALID KEY " FS
           END-WRITE.
           DISPLAY "D10 REC " DY-REC.
           READ DYN-F RECORD INVALID KEY
           DISPLAY "D10 READ INVALID KEY".
           DISPLAY "D10 READ " FS " " DY-REC.
           MOVE 11 TO RK-D.
           MOVE "NEW2" TO DY-REC.
           MOVE "XX" TO FS.
           WRITE DY-REC
               INVALID KEY
               DISPLAY "D11 INVALID KEY " FS
               NOT INVALID KEY
               DISPLAY "D11 NOT INVALID KEY " FS
           END-WRITE.
           CLOSE DYN-F.
           STOP RUN.
       WRITE-ONE.
           ADD 1 TO WS-N.
           MOVE WS-N TO SQ-REC.
           WRITE SQ-REC INVALID KEY
           MOVE WS-N TO WS-N-E
           DISPLAY "C INVALID KEY AT " WS-N-E.
      *>--- test
      *> id: 1985-GR-VIII_4_9_4-3
      *> rules: [1985-GR-VIII.4.9.4-3]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.9.4 GR3 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WSRC PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RFILE.
           MOVE "ZZZZZZZZZZ" TO RREC.
           WRITE RREC FROM WSRC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           READ RFILE AT END DISPLAY "EOF".
           DISPLAY "[" RREC "]".
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM WRFROM.
