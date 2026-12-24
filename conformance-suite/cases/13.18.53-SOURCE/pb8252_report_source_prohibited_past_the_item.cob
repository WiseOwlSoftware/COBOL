      *>--- conformance-case
      *> id: pb8252_report_source_prohibited_past_the_item
      *> rules: [GR-13.18.53.4-2, GR-14.7.4.3-7, 2014-GR-13.18.53.3-2,
      *>    2014-GR-14.7.3.2-7, DOC-A.1-70]
      *> accept: {from: 2014}
      *> requires: [A.1-159, A.3-14, A.3-17, A.3-22, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB8252 - ROUNDED MODE IS PROHIBITED in a report SOURCE clause
      *> and a value too far from zero for the printable item.
      *>
      *> ISO 13.18.53.4 GR2: "If the ROUNDED phrase is specified, the
      *> implicit COMPUTE statement has the corresponding ROUNDED
      *> phrase." 14.7.4.3 rule 7: "If the PROHIBITED phrase is
      *> specified, and the arithmetic value cannot be represented
      *> exactly in the resultant identifier, the EC-SIZE-TRUNCATION
      *> exception condition is set to exist, the size error condition
      *> exists, and the content of the resultant identifier is
      *> unchanged". The unchanged printable item is spaces, as golden
      *> pb3990_report_source_prohibited_keeps_the_item derives, and
      *> the presentation goes on (DOC-A.1-70).
      *>
      *> WS-B = 23, WS-A = 100. GENERATE 1 has WS-F = 7 and WS-H = 1,
      *> which every item holds. GENERATE 2 has WS-F = 1234 and
      *> WS-H = 1.0E+200, which the 64-bit binary format holds.
      *>   COL 1  9(3) WS-F + WS-B PROHIBITED => 030 / 1257: spaces
      *>   COL 5  ZZ9  WS-F PROHIBITED        =>   7 / 1234: spaces
      *>   COL 9  9(3) WS-F, the GR1 MOVE     => 007 / 234
      *>   COL 13 9(3) WS-F TRUNCATION        => 007 / 234 (DOC-A.1-70)
      *>   COL 17 +9.9E+99 WS-A * WS-H PROHIBITED: 100 => +1.0E+02,
      *>          1.0E+202, past the largest exponent: spaces
      *>   COL 26 ZZZ9 WS-F PROHIBITED        =>   7 / 1234
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8252RP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb8252rp.txt".
           SELECT CHK ASSIGN TO "pb8252rp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-PX.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-A    PIC 999   VALUE 100.
       01  WS-B    PIC 999   VALUE 23.
       01  WS-F    PIC 9(4)  VALUE 7.
       01  WS-H    USAGE FLOAT-BINARY-64 VALUE 1.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R-PX PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS WS-F + WS-B
                   ROUNDED MODE IS PROHIBITED.
           03  COLUMN 5  PIC ZZ9 SOURCE IS WS-F
                   ROUNDED MODE IS PROHIBITED.
           03  COLUMN 9  PIC 9(3) SOURCE IS WS-F.
           03  COLUMN 13 PIC 9(3) SOURCE IS WS-F
                   ROUNDED MODE IS TRUNCATION.
           03  COLUMN 17 PIC +9.9E+99 SOURCE IS WS-A * WS-H
                   ROUNDED MODE IS PROHIBITED.
           03  COLUMN 26 PIC ZZZ9 SOURCE IS WS-F
                   ROUNDED MODE IS PROHIBITED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-PX.
           GENERATE DET.
           MOVE 1234 TO WS-F.
           MOVE 1.0E+200 TO WS-H.
           GENERATE DET.
           TERMINATE R-PX.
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
