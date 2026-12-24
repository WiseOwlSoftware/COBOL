      *>--- conformance-case
      *> id: pb7850_step_keeps_repetitions_apart
      *> rules: [SR-13.18.38.3-26, 2002-SR-13.16.36.2-23,
      *>    2014-SR-13.18.38.2-26]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and that file's
      *> logical record structure is the implementor's
      *> (§2023:13.4.5.4 GR4).
      *> §2023:13.18.38.3 SR26: "The value of integer-3 shall be
      *> sufficient to prevent the overlapping of any line (in the
      *> case of vertical repetition) or column (in the case of
      *> horizontal repetition) of any two consecutive repetitions of
      *> the associated report item."
      *> Each group has a STEP that keeps two consecutive repetitions
      *> apart, and prints; W1 = 1 is true and W2 = 1 false.
      *> DA: two five-column items at COLUMN 1, each under a PRESENT
      *> WHEN clause the other lacks, so they may share columns
      *> (§2023:13.18.14.3 SR8 a)). One repetition occupies columns 1
      *> to 5: STEP 5 suffices, and A prints in 1 to 10.
      *> DB: relative items in columns 1 and 10; STEP 1 puts the next
      *> pair in 2 and 11. No column is shared.
      *> DC: columns 1 to 4 (COLUMN PLUS 1 OCCURS 4); STEP 4 puts the
      *> next occurrence in 5 to 8.
      *> DD: two relative lines, each under a PRESENT WHEN clause the
      *> other lacks; STEP 1 puts P on two consecutive lines.
      *> DE1: LINE PLUS 1 repeated twice; STEP 2 puts the next
      *> occurrence on the two lines below: four lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R11LAY21.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R11LAY21.PRT".
           SELECT INF ASSIGN TO "R11LAY21.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  INF.
       01  IN-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W1 PIC 9 VALUE 1.
       01  W2 PIC 9 VALUE 0.
       01  W-EOF PIC X VALUE "N".
       01  W-I PIC 99 VALUE 0.
       01  W-LINE PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD  R1.
       01  DA TYPE DE LINE PLUS 1.
           05  OCCURS 2 TIMES STEP 5.
               07  COLUMN 1 PIC X(5) VALUE "AAAAA"
                   PRESENT WHEN W1 = 1.
               07  COLUMN 1 PIC X(5) VALUE "BBBBB"
                   PRESENT WHEN W2 = 1.
       01  DB TYPE DE LINE PLUS 1.
           05  OCCURS 2 TIMES STEP 1.
               07  COLUMN PLUS 1 PIC X VALUE "C".
               07  COLUMN PLUS 9 PIC X VALUE "D".
       01  DC TYPE DE LINE PLUS 1.
           05  OCCURS 2 TIMES STEP 4.
               07  COLUMN PLUS 1 OCCURS 4 TIMES PIC X VALUE "E".
       01  DD TYPE DE.
           02  OCCURS 2 TIMES STEP 1.
           03  LINE PLUS 1 PRESENT WHEN W1 = 1.
               06  COLUMN 1 PIC X VALUE "P".
           03  LINE PLUS 1 PRESENT WHEN W2 = 1.
               06  COLUMN 1 PIC X VALUE "Q".
       01  DE1 TYPE DE.
           02  OCCURS 2 TIMES STEP 2.
           03  LINE PLUS 1 OCCURS 2 TIMES.
               06  COLUMN 1 PIC X VALUE "R".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DA
           GENERATE DB
           GENERATE DC
           GENERATE DD
           GENERATE DE1
           TERMINATE R1
           CLOSE PRT
           OPEN INPUT INF
           PERFORM UNTIL W-EOF = "Y"
               READ INF
                   AT END
                       MOVE "Y" TO W-EOF
                   NOT AT END
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE INF
           PERFORM SHOW-LINE
           STOP RUN.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN IN-REC = X"0A" OR X"0C"
                   PERFORM SHOW-LINE
               WHEN IN-REC = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO W-I
                   MOVE IN-REC TO W-LINE(W-I:1)
           END-EVALUATE.
       SHOW-LINE.
           IF W-LINE NOT = SPACES
               DISPLAY W-LINE
           END-IF
           MOVE SPACES TO W-LINE
           MOVE 0 TO W-I.
