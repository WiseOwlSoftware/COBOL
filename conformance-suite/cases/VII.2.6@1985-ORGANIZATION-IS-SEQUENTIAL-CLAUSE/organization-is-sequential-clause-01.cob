      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_2_6_2
      *> rules: [1985-FMT-VII.2.6.2]
      *> accept: [85]
      *>---
      *> §1985:VII.2.6.2 (THE ORGANIZATION IS SEQUENTIAL CLAUSE). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the witness-drafting
      *> pass (a rule the audit never drafted) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORGSEQ1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "ORGSEQ1A.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-B ASSIGN TO "ORGSEQ1B.DAT"
               ORGANIZATION SEQUENTIAL.
           SELECT FILE-C ASSIGN TO "ORGSEQ1C.DAT"
               SEQUENTIAL.
           SELECT FILE-D ASSIGN TO "ORGSEQ1D.DAT"
               SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A.
       01  REC-A               PIC X(4).
       FD  FILE-B.
       01  REC-B               PIC X(4).
       FD  FILE-C.
       01  REC-C               PIC X(4).
       FD  FILE-D.
       01  REC-D               PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF              PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A.
           MOVE "A001" TO REC-A. WRITE REC-A.
           MOVE "A002" TO REC-A. WRITE REC-A.
           MOVE "A003" TO REC-A. WRITE REC-A.
           CLOSE FILE-A.
           OPEN INPUT FILE-A.
           MOVE "N" TO WS-EOF.
           PERFORM READ-A UNTIL WS-EOF = "Y".
           CLOSE FILE-A.
           OPEN OUTPUT FILE-B.
           MOVE "B001" TO REC-B. WRITE REC-B.
           MOVE "B002" TO REC-B. WRITE REC-B.
           CLOSE FILE-B.
           OPEN INPUT FILE-B.
           MOVE "N" TO WS-EOF.
           PERFORM READ-B UNTIL WS-EOF = "Y".
           CLOSE FILE-B.
           OPEN OUTPUT FILE-C.
           MOVE "C001" TO REC-C. WRITE REC-C.
           MOVE "C002" TO REC-C. WRITE REC-C.
           CLOSE FILE-C.
           OPEN INPUT FILE-C.
           MOVE "N" TO WS-EOF.
           PERFORM READ-C UNTIL WS-EOF = "Y".
           CLOSE FILE-C.
           OPEN OUTPUT FILE-D.
           MOVE "D001" TO REC-D. WRITE REC-D.
           MOVE "D002" TO REC-D. WRITE REC-D.
           CLOSE FILE-D.
           OPEN INPUT FILE-D.
           MOVE "N" TO WS-EOF.
           PERFORM READ-D UNTIL WS-EOF = "Y".
           CLOSE FILE-D.
           EXIT PROGRAM.
       READ-A.
           READ FILE-A
               AT END MOVE "Y" TO WS-EOF
                      DISPLAY "A END".
           IF WS-EOF = "N"
               DISPLAY REC-A.
       READ-B.
           READ FILE-B
               AT END MOVE "Y" TO WS-EOF
                      DISPLAY "B END".
           IF WS-EOF = "N"
               DISPLAY REC-B.
       READ-C.
           READ FILE-C
               AT END MOVE "Y" TO WS-EOF
                      DISPLAY "C END".
           IF WS-EOF = "N"
               DISPLAY REC-C.
       READ-D.
           READ FILE-D
               AT END MOVE "Y" TO WS-EOF
                      DISPLAY "D END".
           IF WS-EOF = "N"
               DISPLAY REC-D.
       END PROGRAM ORGSEQ1.
      *>--- test
      *> id: g85_bf21_01
      *> rules: [1985-GR-VII.2.6.3-2, 1985-GR-VII.2.6.3-3]
      *> accept: [85]
      *>---
      *> §1985:VII.2.6.3 GR2 - a sequential record is identified by the
      *> predecessor-successor relationship set when it is placed in the
      *> file: three records written in the non-collating order CHARLIE,
      *> ALPHA, BRAVO, the file closed and reopened, read back in that
      *> same order and then AT END (the "E" lines). A file that sorted
      *> or keyed its records would read ALPHA first and fail.
      *> §1985:VII.2.6.3 GR3 - SEQ-I has no ORGANIZATION clause, so is
      *> sequential: the same writes and reads give the same order (the
      *> "I" lines), and its WRITE carries no INVALID KEY phrase, which
      *> only a sequential file allows. An implied organization other
      *> than sequential refuses the WRITE or changes the "I" lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2101.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-E ASSIGN TO "BF2101E.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SEQ-I ASSIGN TO "BF2101I.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-E.
       01  E-REC                PIC X(8).
       FD  SEQ-I.
       01  I-REC                PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-CNT               PIC 9 VALUE 0.
       01  WS-EOF               PIC X VALUE "N".
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-E SEQ-I.
           MOVE "CHARLIE" TO E-REC I-REC.
           WRITE E-REC.
           WRITE I-REC.
           MOVE "ALPHA" TO E-REC I-REC.
           WRITE E-REC.
           WRITE I-REC.
           MOVE "BRAVO" TO E-REC I-REC.
           WRITE E-REC.
           WRITE I-REC.
           CLOSE SEQ-E SEQ-I.
           OPEN INPUT SEQ-E.
           MOVE 0 TO WS-CNT.
           MOVE "N" TO WS-EOF.
           PERFORM READ-E UNTIL WS-EOF = "Y".
           CLOSE SEQ-E.
           OPEN INPUT SEQ-I.
           MOVE 0 TO WS-CNT.
           MOVE "N" TO WS-EOF.
           PERFORM READ-I UNTIL WS-EOF = "Y".
           CLOSE SEQ-I.
           EXIT PROGRAM.
       READ-E.
           READ SEQ-E
               AT END
                   MOVE "Y" TO WS-EOF
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "E END AFTER " WS-CNT-E
               NOT AT END
                   ADD 1 TO WS-CNT
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "E " WS-CNT-E " [" E-REC "]"
           END-READ.
       READ-I.
           READ SEQ-I
               AT END
                   MOVE "Y" TO WS-EOF
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "I END AFTER " WS-CNT-E
               NOT AT END
                   ADD 1 TO WS-CNT
                   MOVE WS-CNT TO WS-CNT-E
                   DISPLAY "I " WS-CNT-E " [" I-REC "]"
           END-READ.
       END PROGRAM G85BF2101.
      *>--- test
      *> id: pb5993-access-random-sequential-file-cites-1985-85
      *> rules: [1985-GR-VII.2.6.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5993. A refusal at 85. §1985:VII.2.6.3 GR3 (cite.py:
      *> OK): "When the ORGANIZATION clause is not specified, sequential
      *> organization is implied." F writes no ORGANIZATION clause, so
      *> it is a sequential file, whose ACCESS MODE clause prints
      *> SEQUENTIAL alone (§1985:VII.2.4.2), and ACCESS MODE IS RANDOM
      *> is refused (COBOL1858). The refusal says the file is
      *> sequential by default and cites §1985:VII.2.6.3 GR3, never
      *> "record sequential" (a COBOL-2002 phrase) or §2023:12.4.5.10.3
      *> GR6. A compiler that accepts the clause, or a refusal citing
      *> another edition's clause, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5993A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p5993a.dat" ACCESS MODE IS RANDOM.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       PROCEDURE DIVISION.
       P-1.
           STOP RUN.
      *>--- test
      *> id: pb742-record-key-no-organization-clause-85
      *> rules: [1985-GR-VII.2.6.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5997 (the 85 half of pb742-record-key-no-
      *> organization- clause). §1985:VII.2.6.3 GR3 (cite.py: OK):
      *> "When the ORGANIZATION clause is not specified, sequential
      *> organization is implied." SQF writes none, so it is
      *> sequential, and its RECORD KEY clause belongs to the indexed
      *> entry alone. The refusal names the omission in the 1985
      *> wording, "sequential by default", and cites the standard as
      *> ANSI §1985:VII.2.6.3 GR3, never "record sequential" (a
      *> COBOL-2002 phrase) or §2023:12.4.5.10.3 GR6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P742N85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb742n85.dat"
               RECORD KEY IS SQ-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC.
          05 SQ-KEY PIC X(5).
          05 SQ-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT SQF
           CLOSE SQF
           STOP RUN.
