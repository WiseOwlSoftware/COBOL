*>--- conformance-case
*> id: pb506_report_operand_lists_2002
*> rules: [SR-13.18.63.3-34, SR-13.18.63.3-35, GR-13.18.63.4-21, GR-13.18.63.4-23,
*>    2002-SR-13.16.61.2-26, 2002-GR-13.16.61.3-7, 2002-GR-13.16.61.3-8,
*>    2002-GR-13.16.61.3-18, 2002-GR-13.16.61.3-19, 2002-GR-13.16.51.3-4]
*> accept: [2002]
*> requires: [A.1-159]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: it reads the report file back byte by byte, and that file's report writer logical record structure
*> is the implementor's (§2002:13.3.4.3 GR4).
      *> THE EARLIEST EDITION AT WHICH THE OPERAND LIST CAN EXIST (kb/Work PB506).  The multiple COLUMN clause, the
      *> COLUMNS/ARE spellings and the SOURCES spelling are COBOL-2002 introductions (COBOL0900 below 2002; the
      *> version-matrix rows report-multi-column-2002 and report-multi-source-2002 pin those gates), so COBOL-2002
      *> is the oldest edition at which a conforming multi-operand VALUE or SOURCE clause can be written.
      *>
      *> THE REPORT IS READ BACK byte by byte through a second file description of the same physical file, whose
      *> organization is sequential: ORGANIZATION IS LINE SEQUENTIAL is a COBOL-2023 introduction.  A line feed ends
      *> a line, a carriage return is dropped, and only a line that holds something is shown.
      *>
      *> DERIVATION OF THE EXPECTED LINE.  One TYPE DE group of one line, six entries, two GENERATEs, no control and
      *> nothing suppressed: the same line twice.
      *>   Where: "Integer-1 specifies an absolute column number" (§2002:13.16.14.3 GR6a), the item's leftmost (GR6b).
      *>   cols 1, 6, 11  PIC X(3), VALUES ARE "AAA" "BBB" "CCC".  The COLUMN clause of three operands makes a repeating
      *>     entry of three (§2002:13.13.3 GR3), as many as the VALUE operands (§2002:13.16.61.2 SR26), and "successive
      *>     operands are assigned to successive repeating printable items" (§2002:13.16.61.3 GR19): AAA, BBB, CCC.
      *>   cols 16, 21    PIC X(3), SOURCES ARE WS-P WS-Q: the same rule for SOURCE (§2002:13.16.51.3 GR4): PPP, QQQ.
      *>   The other three print what the VALUE clause gives them (§2002:13.16.61.3 GR18: "The value of literal-1 is used
      *>     for the content of the printable item whenever it is printed"), under that clause's rule of format 4 that
      *>     "initialization is not affected by a JUSTIFIED clause and no editing takes place" (§2002:13.16.61.3 GR7) and
      *>     its next, "Initialization is not affected by any BLANK WHEN ZERO clause that may be specified" (GR8):
      *>   col 26         PIC XXBXX VALUE "AB CD": AB CD, where a MOVE would edit it to "AB  C".
      *>   col 34         PIC X(5) JUSTIFIED RIGHT VALUE "AB": "AB   ", where a MOVE would give "   AB".
      *>   col 40         PIC ZZZ9 BLANK WHEN ZERO VALUE "0000": 0000, where a MOVE would print spaces.
      *> The columns between the items are spaces, so the line is, with a ruler:
      *>   1234567890123456789012345678901234567890123
      *>   AAA  BBB  CCC  PPP  QQQ  AB CD   AB    0000
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB506OL02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb506ol02.rpt".
           SELECT CHK ASSIGN TO "pb506ol02.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-OL.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-P    PIC X(3)  VALUE "PPP".
       01  WS-Q    PIC X(3)  VALUE "QQQ".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(60) VALUE SPACES.
       REPORT SECTION.
       RD  R-OL PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 6 11 PIC X(3) VALUES ARE "AAA" "BBB" "CCC".
           03  COLUMNS ARE 16 21  PIC X(3) SOURCES ARE WS-P WS-Q.
           03  COLUMN 26 PIC XXBXX VALUE "AB CD".
           03  COLUMN 34 PIC X(5) JUSTIFIED RIGHT VALUE "AB".
           03  COLUMN 40 PIC ZZZ9 BLANK WHEN ZERO VALUE "0000".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-OL.
           DISPLAY "GEN-1".
           GENERATE DET.
           DISPLAY "GEN-2".
           GENERATE DET.
           TERMINATE R-OL.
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
           DISPLAY "DONE".
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
