      *>--- conformance-case
      *> id: column_placement_every_operand
      *> rules: [GR-13.18.14.4-8, GR-13.18.14.4-10,
      *>    2002-FMT-13.16.14.1, 2002-SR-13.16.14.2-10,
      *>    2002-GR-13.16.14.3-3, 2002-GR-13.16.14.3-6,
      *>    2002-GR-13.16.14.3-8, 2002-GR-13.16.14.3-9,
      *>    2002-GR-13.16.14.3-10, 2002-GR-13.13.3-3,
      *>    2002-SR-13.16.61.2-26, 2014-GR-13.15.3-3, FMT-13.18.14.2,
      *>    GR-13.18.14.4-1, 2002-GR-13.16.14.3-7,
      *>    2014-SR-13.18.20.2-2, 2002-SR-13.16.18.2-1,
      *>    2002-GR-13.16.14.3-1, GR-13.18.14.4-7, SR-13.18.14.3-10,
      *>    GR-13.15.4-3, GR-13.18.14.4-9, SR-13.18.20.3-2,
      *>    SR-13.18.63.3-35, 2014-SR-13.18.14.2-10]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3: where each printable item stands on its
      *> line. The program reads the print file back and shows each
      *> line that is not blank; the characters that end a line or
      *> a page are dropped.
      *> Line 1: 3 is the leftmost column (GR6b): AB at 3-4. RIGHT
      *> 10 and three characters (GR6c): CDE at 8-10. CENTER 14,
      *> odd size (GR6d1): FGH at 13-15. CENTER 20, even size
      *> (GR6d2): leftmost 20 - 2 + 1: IJKL at 19-22. PLUS 2 from
      *> the counter 22 (GR8, GR9): M at 24; + 1: N at 25. Columns
      *> no item holds are spaces (GR10).
      *> Line 2: a relative first item starts at its integer (GR8):
      *> PQ at 5-6. The printable size is the picture's (GR3):
      *> Z,ZZ9 is five columns, 42 is three spaces and 42 at 10-14;
      *> an item with no picture has its literal's size: RST at
      *> 15-17, so U is at 18.
      *> Line 3: three operands and three values, one each
      *> (§2002:13.16.61.2 SR26): A1 at 1, A2 at 5, A3 at 9; the
      *> counter is 10, so + 2 + 1 puts Z at 12 and 13.
      *> Line 4: CENTER applies to each operand: MMM at 2, 8 and
      *> 14.
      *> Fails if RIGHT or CENTER is read as LEFT, if a relative
      *> operand counts from the first column of the item before
      *> it, or if a multiple clause makes one item.
      *> §2023:13.18.14.4 GR8 and GR10 have the same text. Fails if a
      *> relative column counts from the leftmost column of the item
      *> before it, or is not the leftmost column of a first item; or if
      *> the columns between items hold anything but spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLPLC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "COLPLC.TXT".
           SELECT CHK ASSIGN TO "COLPLC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-N     PIC 9(4)  VALUE 42.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(32) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE LIMITS ARE 60 LINES 32 COLUMNS.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN NUMBER IS 3 PIC X(2) VALUE "AB".
               05  COLUMN NUMBER RIGHT IS 10 PIC X(3) VALUE "CDE".
               05  COL CENTER 14 PIC X(3) VALUE "FGH".
               05  COL NUMBER CENTER 20 PIC X(4) VALUE "IJKL".
               05  COLUMN PLUS 2 PIC X VALUE "M".
               05  COL NUMBER + 1 PIC X VALUE "N".
           03  LINE PLUS 1.
               05  COLUMN PLUS 5 PIC X(2) VALUE "PQ".
               05  COLUMN RIGHT 14 PIC Z,ZZ9 SOURCE W-N.
               05  COLUMN PLUS 1 VALUE "RST".
               05  COLUMN PLUS 1 PIC X VALUE "U".
           03  LINE PLUS 1.
               05  COLUMNS LEFT 1 5 9 PIC XX VALUES "A1" "A2" "A3".
               05  COLS + 2 + 1 PIC X VALUE "Z".
           03  LINE PLUS 1.
               05  COLUMN NUMBERS CENTER ARE 3 9 15 PIC XXX
                   VALUE "MMM".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
       GENERATE D1.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           STOP RUN.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 32
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
