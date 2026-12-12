      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1_1-1
      *> rules: [1985-GR-IV.6.4.2.1.1.1-1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1.1 GR1 (Definition of Conditional Statement).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDCOND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "RDCONDF"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE
           LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT INFILE.
           MOVE "HELLO" TO IN-REC.
           WRITE IN-REC.
           CLOSE INFILE.
           OPEN INPUT INFILE.
           READ INFILE AT END DISPLAY "EOF 1"
               NOT AT END DISPLAY IN-REC
           END-READ.
           READ INFILE AT END DISPLAY "EOF 2"
               NOT AT END DISPLAY "UNEXPECTED"
           END-READ.
           CLOSE INFILE.
           EXIT PROGRAM.
       END PROGRAM RDCOND.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1_1-2
      *> rules: [1985-GR-IV.6.4.2.1.1.1-2]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1.1 GR2 (Definition of Conditional Statement).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDINV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "RECORD-ONE" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 2 TO WS-KEY.
           READ REL-FILE
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "FOUND"
           END-READ.
           MOVE 1 TO WS-KEY.
           READ REL-FILE
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "FOUND"
           END-READ.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM CONDINV.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1_1-3
      *> rules: [1985-GR-IV.6.4.2.1.1.1-3]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1.1 GR3 (Definition of Conditional Statement).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           MOVE "LINE ONE" TO PRT-REC.
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
               AT END-OF-PAGE
                   DISPLAY "EOP"
               NOT AT END-OF-PAGE
                   DISPLAY "NOT EOP"
           END-WRITE.
           DISPLAY "DONE".
           CLOSE PRT-FILE.
           EXIT PROGRAM.
       END PROGRAM EOPTEST.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1_1-4
      *> rules: [1985-GR-IV.6.4.2.1.1.1-4]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1.1 GR4 (Definition of Conditional Statement).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SIZETST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-N  PIC 9 VALUE 9.
000600 01  WS-M  PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       01  WS-M-E PIC X.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     ADD 1 TO WS-N
001000         ON SIZE ERROR DISPLAY "SIZE ERROR"
001100         NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
001200     END-ADD.
           MOVE WS-N TO WS-N-E
001300     DISPLAY WS-N-E.
001400     ADD 1 TO WS-M
001500         ON SIZE ERROR DISPLAY "SIZE ERROR"
001600         NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
001700     END-ADD.
           MOVE WS-M TO WS-M-E
001800     DISPLAY WS-M-E.
001900     EXIT PROGRAM.
       END PROGRAM SIZETST.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1_1-5
      *> rules: [1985-GR-IV.6.4.2.1.1.1-5]
      *> portable: unverified
      *>---
      *> §1985:IV.6.4.2.1.1.1 GR5 (Definition of Conditional Statement).
      *> A refusal: the rule forbids line 14 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2796 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVCND.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 9.
       01  WS  PIC X(10).
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS QN.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO N ON SIZE ERROR
               RECEIVE CDIN MESSAGE INTO WS NO DATA CONTINUE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1_1-6
      *> rules: [1985-GR-IV.6.4.2.1.1.1-6]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1.1 GR6 (Definition of Conditional Statement).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR6TST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SRC PIC X(5) VALUE "ABCDE".
       01  WS-DST PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       P1.
           STRING WS-SRC DELIMITED BY SIZE INTO WS-DST
               ON OVERFLOW DISPLAY "OVERFLOW"
               NOT ON OVERFLOW DISPLAY "NO OVERFLOW"
           END-STRING.
           DISPLAY WS-DST.
           EXIT PROGRAM.
       END PROGRAM GR6TST.
      *>--- test
      *> id: 1985-GR-IV_6_4_2_1_1_1-7
      *> rules: [1985-GR-IV.6.4.2.1.1.1-7]
      *> accept: [85]
      *>---
      *> §1985:IV.6.4.2.1.1.1 GR7 (Definition of Conditional Statement).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       PROCEDURE DIVISION.
       P1.
           CALL "SUBPG"
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           DISPLAY "DONE"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       PROCEDURE DIVISION.
       S1.
           DISPLAY "IN SUB"
           EXIT PROGRAM.
       END PROGRAM SUBPG.
       END PROGRAM MAINPG.
