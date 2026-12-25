      *>--- conformance-case
      *> id: upper_limits_beside_or_page_headings
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7, 2002-SR-13.16.33.2-9, 2014-SR-13.18.35.2-9, SR-13.18.35.3-9, 2002-GR-13.16.55.3-6, 2014-GR-13.18.57.3-6, GR-13.18.57.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11, A.1-159]
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.4 GR7 d), the upper limit of a body group in a
      *> report that has a control heading with the OR PAGE phrase (GR7
      *> of §2014:13.18.57.3 and of §2002:13.16.55.3). FIRST DETAIL is 2.
      *> 1. a control heading at the same or a higher level than the
      *> highest OR PAGE heading: "the line given by the FIRST DETAIL
      *> integer": the heading YR of R3 may be on line 2, and H1 of R1
      *> is.
      *> 2. a control heading at a lower level: "the line following the
      *> last line of the next higher-level control heading": H2 has line
      *> 3, after H1 on line 2.
      *> 4. a control footing: "the line following the last line of the
      *> lowest-level control heading with an OR PAGE phrase at the same
      *> level as the control footing, or higher": F2 has line 3, after
      *> H3 on line 2. With no such heading it is FIRST DETAIL: the
      *> footing YR of R3 may be on line 2. R3 is described only.
      *> R1: the third detail is on page 2, after H1. With MO 2, H2 needs
      *> line 3 and LINE-COUNTER is 3: page 3. R2: F2 needs line 3 and
      *> LINE-COUNTER is 3: page 2, where the OR PAGE heading H3 is
      *> first.
      *> Fails if one of the absolute lines is refused as above the upper
      *> limit, or if a group is on another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPLIMOP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "UPLIMOP.TXT".
           SELECT CHK ASSIGN TO "UPLIMOP.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2 R3.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  YR PIC 9 VALUE 1.
       01  MO PIC 9 VALUE 1.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I PIC 999 VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R1 CONTROLS ARE YR MO PAGE LIMIT IS 5 LINES
           HEADING 1 FIRST DETAIL 2.
       01  H1 TYPE CONTROL HEADING YR OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "HY".
           03  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
           03  COLUMN 7 PIC 9 SOURCE PAGE-COUNTER.
       01  H2 TYPE CONTROL HEADING MO LINE 3.
           03  COLUMN 1 PIC XX VALUE "HM".
           03  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
           03  COLUMN 7 PIC 9 SOURCE PAGE-COUNTER.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "D ".
           03  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
           03  COLUMN 7 PIC 9 SOURCE PAGE-COUNTER.
       RD  R2 CONTROL IS MO PAGE LIMIT IS 5 LINES
           HEADING 1 FIRST DETAIL 2.
       01  H3 TYPE CONTROL HEADING MO OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "HM".
           03  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
           03  COLUMN 7 PIC 9 SOURCE PAGE-COUNTER.
       01  D2 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "D ".
           03  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
           03  COLUMN 7 PIC 9 SOURCE PAGE-COUNTER.
       01  F2 TYPE CONTROL FOOTING MO LINE 3.
           03  COLUMN 1 PIC XX VALUE "FM".
           03  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
           03  COLUMN 7 PIC 9 SOURCE PAGE-COUNTER.
       RD  R3 CONTROLS ARE YR MO PAGE LIMIT IS 5 LINES
           HEADING 1 FIRST DETAIL 2.
       01  TYPE CONTROL HEADING YR LINE 2.
           03  COLUMN 1 PIC XX VALUE "HY".
       01  TYPE CONTROL HEADING MO OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "HM".
       01  D3 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "D ".
       01  TYPE CONTROL FOOTING YR LINE 2.
           03  COLUMN 1 PIC XX VALUE "FY".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           GENERATE D1
           GENERATE D1
           MOVE 2 TO MO
           GENERATE D1
           TERMINATE R1
           INITIATE R2
           GENERATE D2
           TERMINATE R2
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM SHOW-LINE
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
               PERFORM SHOW-LINE
           ELSE
               ADD 1 TO WS-I
               IF WS-I NOT > 8
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES DISPLAY "[" WS-LINE "]" END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.
