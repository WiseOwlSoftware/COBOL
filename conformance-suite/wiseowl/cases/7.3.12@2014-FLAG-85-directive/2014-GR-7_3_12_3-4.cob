      *>--- conformance-case
      *> id: 2014-GR-7_3_12_3-4
      *> rules: [2014-GR-7.3.12.3-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.12.3 GR4: under each option alone its constructs
      *> are flagged and neither a control nor the construct of
      *> another option; under ALL every one.
      *> The program reads its own listing (option listing=on,
      *> <id>.lst) and prints the line number of each warning of
      *> the directive. Line 148 (SET VG-OK under ALL) is printed
      *> twice, once for SET (item h) and once for ZERO-LENGTH
      *> (item k: VG can be a zero-length item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4F85ALL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
       >>FLAG-85 STANDARD-1
           ALPHABET A1 IS STANDARD-1
       >>FLAG-85 ALL OFF
       >>FLAG-85 STANDARD-2
           ALPHABET A2 IS STANDARD-2
       >>FLAG-85 ALL OFF
       >>FLAG-85 STANDARD-1
           ALPHABET A3 IS STANDARD-2
       >>FLAG-85 ALL OFF
       >>FLAG-85 STANDARD-2
           ALPHABET A4 IS STANDARD-1
       >>FLAG-85 ALL OFF
       >>FLAG-85 ALL
           ALPHABET A5 IS STANDARD-1
           ALPHABET A6 IS STANDARD-2
           ALPHABET A7 IS NATIVE.
       >>FLAG-85 ALL OFF
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LST ASSIGN TO "2014-GR-7_3_12_3-4.lst".
           SELECT FZ0 ASSIGN TO "f0.dat".
           SELECT FZ1 ASSIGN TO "f1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD LST.
       01 ONE-CH PIC X.
       FD FZ0 RECORD VARYING FROM 0 TO 10 DEPENDING ON RL.
       01 R0 PIC X(10).
       FD FZ1 RECORD VARYING FROM 1 TO 10 DEPENDING ON RL.
       01 R1F PIC X(10).
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 N PIC 999 VALUE 0.
       01 L PIC X(132) VALUE SPACES.
       01 I PIC 9 VALUE 1.
       01 G1.
          05 GE OCCURS 2.
             10 F1 PIC 9 VALUE 3.
       01 G2.
          05 F1 PIC 9.
       01 ED PIC Z9 VALUE " 7".
       01 NUM PIC 99.
       01 DA PIC S99 VALUE 7.
       01 DB PIC 99 VALUE 2.
       01 DS PIC S99 VALUE 2.
       01 DQ PIC 99.
       01 DQS PIC S99.
       01 DR PIC S99.
       01 X31 PIC X(31) VALUE ZERO.
       01 X32 PIC X(32) VALUE ZERO.
       01 N2 PIC 99.
       01 RN PIC 9V9(5).
       01 NV PIC 999.
       01 RL PIC 99.
       01 CNT PIC 9 VALUE 3.
       01 VG.
          88 VG-OK VALUE "AAA".
          05 TB OCCURS 0 TO 5 DEPENDING ON CNT PIC X.
       01 FG PIC X(3).
          88 FG-OK VALUE "AAA".
       01 DL PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       P0.
           GO TO P2.
       P1.
           OPEN INPUT FZ0 FZ1
       >>FLAG-85 CORRESPONDING
           MOVE CORRESPONDING GE (I) TO G2
           ADD CORRESPONDING GE (I) TO G2
           SUBTRACT CORRESPONDING GE (I) FROM G2
           MOVE CORRESPONDING GE (1) TO G2
           MOVE ED TO NUM
       >>FLAG-85 ALL OFF
       >>FLAG-85 DE-EDITING
           MOVE ED TO NUM
           MOVE NUM TO ED
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
       >>FLAG-85 ALL OFF
       >>FLAG-85 DIVIDE
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
           DIVIDE DB BY DS GIVING DQ REMAINDER DR
           DIVIDE DA BY DS GIVING DQS REMAINDER DR
           DIVIDE DB BY DB GIVING DQ REMAINDER DR
           COMPUTE RN = FUNCTION MAX (FUNCTION RANDOM (3) 2)
       >>FLAG-85 ALL OFF
       >>FLAG-85 FUNCTION-ARGUMENT
           COMPUTE RN = FUNCTION MAX (FUNCTION RANDOM (3) 2)
           COMPUTE RN = FUNCTION RANDOM (3)
           MOVE X32 TO N2
       >>FLAG-85 ALL OFF
       >>FLAG-85 MOVE
           MOVE X32 TO N2
           MOVE "00000000000000000000000000000001" TO N2
           MOVE X31 TO N2
           COMPUTE NV = FUNCTION NUMVAL ("12")
       >>FLAG-85 ALL OFF
       >>FLAG-85 NUMVAL
           COMPUTE NV = FUNCTION NUMVAL ("12")
           COMPUTE NV = FUNCTION NUMVAL-C ("12")
           COMPUTE NV = FUNCTION ABS (3)
           SET VG-OK TO TRUE
       >>FLAG-85 ALL OFF
       >>FLAG-85 SET
           SET VG-OK TO TRUE
           SET FG-OK TO TRUE
           READ FZ0
       >>FLAG-85 ALL OFF
       >>FLAG-85 ZERO-LENGTH
           READ FZ0
           DISPLAY VG
           DISPLAY DL
           READ FZ1
           DISPLAY FG
           MOVE CORRESPONDING GE (I) TO G2
       >>FLAG-85 ALL OFF
       >>FLAG-85 ALL
           MOVE CORRESPONDING GE (I) TO G2
           ADD CORRESPONDING GE (I) TO G2
           SUBTRACT CORRESPONDING GE (I) FROM G2
           MOVE ED TO NUM
           DIVIDE DA BY DB GIVING DQ REMAINDER DR
           DIVIDE DB BY DS GIVING DQ REMAINDER DR
           COMPUTE RN = FUNCTION MAX (FUNCTION RANDOM (3) 2)
           MOVE X32 TO N2
           MOVE "00000000000000000000000000000001" TO N2
           COMPUTE NV = FUNCTION NUMVAL ("12")
           COMPUTE NV = FUNCTION NUMVAL-C ("12")
           SET VG-OK TO TRUE
           READ FZ0
           DISPLAY VG
           DISPLAY DL
           MOVE CORRESPONDING GE (1) TO G2
           MOVE NUM TO ED
           DIVIDE DA BY DS GIVING DQS REMAINDER DR
           DIVIDE DB BY DB GIVING DQ REMAINDER DR
           COMPUTE RN = FUNCTION RANDOM (3)
           MOVE X31 TO N2
           COMPUTE NV = FUNCTION ABS (3)
           SET FG-OK TO TRUE
           READ FZ1
           DISPLAY FG
       >>FLAG-85 ALL OFF
           CONTINUE.
       P2.
           OPEN INPUT LST
           PERFORM UNTIL AT-END = "Y"
               READ LST
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       IF ONE-CH = X"0A"
                           IF L (9:17) = "warning COBOL7390"
                               DISPLAY L (1:6)
                           END-IF
                           MOVE SPACES TO L
                           MOVE 0 TO N
                       ELSE
                           IF N < 132
                               ADD 1 TO N
                               MOVE ONE-CH TO L (N:1)
                           END-IF
                       END-IF
               END-READ
           END-PERFORM
           CLOSE LST
           STOP RUN.
