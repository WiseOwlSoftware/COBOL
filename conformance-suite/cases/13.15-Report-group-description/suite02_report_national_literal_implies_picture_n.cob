      *>--- conformance-case
      *> id: suite02_report_national_literal_implies_picture_n
      *> rules: [2002-SR-13.13.2-14, 2014-SR-13.15.2-14,
      *>    SR-13.15.3-14]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.13.2 SR14 (§2014:13.15.2 SR14, §2023:13.15.3
      *> SR14): the PICTURE clause may be omitted when the VALUE
      *> clause has a national literal, and PICTURE N(length) is
      *> implied. The first line of the report has the national
      *> literal N"XY" without a PICTURE clause, the second line
      *> has it with PICTURE N(2), and the third line has it with
      *> PICTURE N(1), which is another line.
      *> A compiler that implies another picture prints a first
      *> line that is not the second one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RNL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02RNLR".
           SELECT CHK ASSIGN TO "S02RNLR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-END PIC X.
       01  W-L PIC 99.
       01  W-I PIC 99.
       01  W-LINES.
           05  W-LINE PIC X(40) OCCURS 5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 VALUE N"XY".
               05  COLUMN PLUS 1 PIC X VALUE "Z".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC N(2) VALUE N"XY".
               05  COLUMN PLUS 1 PIC X VALUE "Z".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC N(1) VALUE N"X".
               05  COLUMN PLUS 1 PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE PRT
           MOVE "N" TO W-END
           MOVE 1 TO W-L
           MOVE 0 TO W-I
           MOVE SPACES TO W-LINES
           OPEN INPUT CHK
           PERFORM UNTIL W-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-END
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           IF W-LINE (1) = W-LINE (2)
               DISPLAY "PICTURE N(2) IMPLIED"
           ELSE
               DISPLAY "ANOTHER PICTURE IMPLIED"
           END-IF
           IF W-LINE (3) NOT = SPACES AND W-LINE (1) NOT = W-LINE (3)
               DISPLAY "NOT PICTURE N"
           END-IF
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               IF W-I > 0
                   ADD 1 TO W-L
                   MOVE 0 TO W-I
               END-IF
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO W-I
                   MOVE CHK-REC TO W-LINE (W-L) (W-I:1)
               END-IF
           END-IF.
