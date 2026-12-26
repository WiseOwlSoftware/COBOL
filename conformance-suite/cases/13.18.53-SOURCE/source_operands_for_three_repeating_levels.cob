      *>--- conformance-case
      *> id: source_operands_for_three_repeating_levels
      *> rules: [SR-13.18.53.3-6, 2014-SR-13.18.53.2-6,
      *>    2002-SR-13.16.51.2-6]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.53.3 SR6 (§2014:13.18.53.2 SR6, §2002:13.16.51.2
      *> SR6): the number of operands "shall be equal to the number of
      *> repetitions of the repeating entry or the same number
      *> multiplied by the number of repetitions of any number of
      *> successive repeating entries at higher levels". The entry has 2
      *> repetitions, the entries above it 3 and 2: 2 * 3 * 2 = 12
      *> operands. They go to the printable items "horizontally and then
      *> vertically" (§2023:13.18.53.4 GR4): six to each line, in
      *> columns 1, 5, 9, 13, 17 and 21.
      *> Fails if only the nearest higher repeating entry is multiplied
      *> in, so that 12 operands are too many for 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCTHREE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "srcthree.txt".
           SELECT CHK ASSIGN TO "srcthree.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       01  I PIC 99 VALUE 0.
       01  LIN PIC X(40) VALUE SPACES.
       01  W01 PIC X(3) VALUE "AAA".
       01  W02 PIC X(3) VALUE "BBB".
       01  W03 PIC X(3) VALUE "CCC".
       01  W04 PIC X(3) VALUE "DDD".
       01  W05 PIC X(3) VALUE "EEE".
       01  W06 PIC X(3) VALUE "FFF".
       01  W07 PIC X(3) VALUE "GGG".
       01  W08 PIC X(3) VALUE "HHH".
       01  W09 PIC X(3) VALUE "III".
       01  W10 PIC X(3) VALUE "JJJ".
       01  W11 PIC X(3) VALUE "KKK".
       01  W12 PIC X(3) VALUE "LLL".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DE.
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  OCCURS 3 TIMES STEP 8.
                   04  COLUMN 1 PIC X(3) OCCURS 2 TIMES STEP 4
                       SOURCES ARE W01 W02 W03 W04 W05 W06
                                   W07 W08 W09 W10 W11 W12.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL EOF-SW = "Y"
               READ CHK
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM SHOW-LINE
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO I
                   MOVE CHK-REC TO LIN (I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF I > 0
               DISPLAY "[" LIN (1:I) "]"
               MOVE SPACES TO LIN
               MOVE 0 TO I
           END-IF.
