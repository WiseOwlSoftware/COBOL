      *>--- conformance-case
      *> id: report_usage_national_in_each_repetition
      *> rules: [GR-13.18.38.4-11, 2014-GR-13.18.38.3-11,
      *>     2002-GR-13.16.36.3-11]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR11: "Any PICTURE, USAGE, SIGN, VALUE,
      *> JUSTIFIED, BLANK WHEN ZERO, or GROUP INDICATE clauses have the
      *> same effect on each repetition as they would on a single data
      *> item without the OCCURS clause." Line 1 repeats PIC 99 USAGE
      *> NATIONAL in the columns 1 and 6, line 2 has the national
      *> literal N"12" in two entries at the same columns, so the two
      *> lines are equal. Fails if the USAGE clause reaches the first
      *> repetition alone, or none: the digits printed as alphanumeric
      *> characters have other codes wherever the national character
      *> set is not the alphanumeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCRNAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "OCRNATR".
           SELECT CHK ASSIGN TO "OCRNATR".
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
           05  W-LINE PIC X(60) OCCURS 5.
       01  W-N PIC 99 VALUE 12.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 USAGE NATIONAL OCCURS 2 TIMES
                       STEP 5 SOURCE W-N.
               05  COLUMN PLUS 1 PIC X VALUE "Z".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC N(2) VALUE N"12".
               05  COLUMN 6 PIC N(2) VALUE N"12".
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
           IF W-LINE (1) = W-LINE (2) AND W-LINE (1) NOT = SPACES
               DISPLAY "NATIONAL DIGITS TWICE"
           ELSE
               DISPLAY "OTHER DIGITS"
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
