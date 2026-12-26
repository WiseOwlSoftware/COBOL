      *>--- conformance-case
      *> id: pb7034_report_group_entry_formats_85
      *> rules: [1985-FMT-XIII.3.9.2, 1985-SR-XIII.3.9.3-1,
      *>     1985-SR-XIII.3.9.3-3, 1985-SR-XIII.3.9.3-4,
      *>     1985-SR-XIII.3.9.3-5, 1985-SR-XIII.3.9.3-6,
      *>     1985-SR-XIII.3.9.3-8, 1985-SR-XIII.3.9.3-9,
      *>     1985-GR-XIII.3.9.4-1, 1985-GR-XIII.3.9.4-2,
      *>     1985-FMT-XIII.3.11.2, 1985-SR-XIII.3.11.3-1,
      *>     1985-SR-XIII.3.11.3-2, 1985-FMT-XIII.3.12.2,
      *>     1985-SR-XIII.3.13.3-1, 1985-SR-XIII.3.14.3-1,
      *>     1985-SR-XIII.3.14.3-2, 1985-FMT-XIII.3.17.2,
      *>     1985-SR-XIII.3.17.3-2, 1985-SR-XIII.3.17.3-3,
      *>     1985-GR-XIII.3.17.4-1, 1985-GR-XIII.3.17.4-4,
      *>     1985-FMT-XIII.3.18.2, 1985-SR-XIII.3.18.3-1,
      *>     1985-SR-XIII.3.18.3-2, 1985-FMT-XIII.3.21.2,
      *>     1985-SR-XIII.3.21.3-3, 1985-FMT-XIII.3.22.2,
      *>     1985-SR-XIII.3.22.3-1, 1985-SR-XIII.3.22.3-2,
      *>     1985-GR-XIII.3.22.4-1, 1985-SR-XIII.3.9.3-10,
      *>    1985-GR-XIII.3.11.4-3, 1985-SR-XIII.3.20.3-4]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.9.3 SR3 - level numbers 48 (format 2) and 49
      *> (format 3); SR4 and SR9 - a group of one, two or three
      *> levels, the LINE clause only on the entry above its COLUMN
      *> entries; SR5 - D1 and D2 are named because GENERATE refers to
      *> them; SR6 - the format 2 entry holds LINE; SR8 - USAGE on
      *> format 1, 2 and 3 entries over printable items; clause
      *> XIII.3.9.4 GR1 and GR2 - the entry and the BLANK WHEN ZERO,
      *> JUSTIFIED and PICTURE clauses of the Nucleus; clause
      *> XIII.3.11 COLUMN NUMBER with and without NUMBER IS; clause
      *> XIII.3.12 - an item with a data-name (ITM) and items without;
      *> clause XIII.3.13 GROUP INDICATE in a detail group; clause
      *> XIII.3.14 level numbers 01 to 49; clause XIII.3.17 SIGN with
      *> SEPARATE CHARACTER (leading) and SEPARATE (trailing); clause
      *> XIII.3.18 SOURCE of a Working-Storage item (a COMP item,
      *> converted automatically); clause XIII.3.21 USAGE IS DISPLAY,
      *> USAGE DISPLAY and DISPLAY; clause XIII.3.22 VALUE with a
      *> signed literal and a signed PICTURE.
      *> DERIVATION. Columns of the print lines (the RWCS supplies
      *> spaces elsewhere). Item 1 is at column 1 for 2 positions,
      *> item 2 at 4 for 3, the signed item at 8 (the separate sign
      *> counts in the size: 2 positions), the BLANK WHEN ZERO item at
      *> 11 for 2, the justified item at 14 for 4, the signed VALUE
      *> item at 19 for 3 (two digits and the trailing sign). GENERATE
      *> 1 is the first presentation after INITIATE, so the GROUP
      *> INDICATE items show their SOURCE and VALUE: AA and VAL; +5
      *> (leading separate sign), zero shows two spaces, AB moves
      *> right-justified as two spaces then AB, and -12 shows 12-.
      *> GENERATE 2: same control value, so the two GROUP INDICATE
      *> items are spaces; -3, 07, CD. GENERATE 3: WS-A changed, a
      *> control break, so the items show again: BB VAL, +1, 12, EF.
      *> D2 prints LEVEL. The read-back shows 21 positions per line.
      *> Fails to translate if an entry form is refused; or with a
      *> different column, sign, blank item or indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034G.RPT".
           SELECT CHK ASSIGN TO "PB7034G.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-A    PIC XX.
       01  WS-N    PIC S9 COMP.
       01  WS-Z    PIC 99.
       01  WS-T    PIC XX.
       REPORT SECTION.
       RD  R1 CONTROL IS WS-A.
       01  D1 TYPE IS DETAIL LINE NUMBER IS PLUS 1 USAGE IS DISPLAY.
           02  COLUMN NUMBER IS 1 PIC X(2) SOURCE IS WS-A
               GROUP INDICATE.
           02  COLUMN 4 PICTURE IS X(3) VALUE IS "VAL" GROUP INDICATE.
           02  COLUMN 8 PIC S9 SIGN IS LEADING SEPARATE CHARACTER
               SOURCE WS-N.
           02  COLUMN 11 PIC 99 USAGE DISPLAY SOURCE WS-Z
               BLANK WHEN ZERO.
           02  COLUMN 14 PIC X(4) DISPLAY SOURCE WS-T
               JUSTIFIED RIGHT.
           02  ITM COLUMN 19 PIC S99 SIGN TRAILING SEPARATE
               VALUE -12.
       01  D2 TYPE DETAIL.
           48  LINE PLUS 1.
               49  COLUMN 1 PIC X(5) VALUE "LEVEL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE "AA" TO WS-A.
           MOVE 5 TO WS-N.
           MOVE 0 TO WS-Z.
           MOVE "AB" TO WS-T.
           GENERATE D1.
           MOVE -3 TO WS-N.
           MOVE 7 TO WS-Z.
           MOVE "CD" TO WS-T.
           GENERATE D1.
           MOVE "BB" TO WS-A.
           MOVE 1 TO WS-N.
           MOVE 12 TO WS-Z.
           MOVE "EF" TO WS-T.
           GENERATE D1.
           GENERATE D2.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.

       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF OR CHK-REC = SYM-FF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR
                   ADD 1 TO WS-I
                   IF WS-I NOT > 40
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:21) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
