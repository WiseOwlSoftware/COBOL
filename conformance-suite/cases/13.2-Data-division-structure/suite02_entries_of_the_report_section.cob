      *>--- conformance-case
      *> id: suite02_entries_of_the_report_section
      *> rules: [FMT-13.2.1, FMT-13.8.2, 2002-FMT-13.7.1]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.8.2 (§2002:13.7.1): a report description entry is
      *> followed by constant entries and report group description
      *> entries, and the group of entries may be repeated. The
      *> constant of each report is used in its detail group. A
      *> compiler that refuses a constant entry in the report
      *> section, or a second RD entry, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02RSER".
           SELECT CHK ASSIGN TO "S02RSER".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-END PIC X.
       01  W-L PIC 99.
       01  W-I PIC 99.
       01  W-LINES.
           05  W-LINE PIC X(40) OCCURS 5.
       REPORT SECTION.
       RD  R1.
       01  K1 CONSTANT AS "ONE".
       01  D1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE K1.
       RD  R2.
       01  K2 CONSTANT AS "TWO".
       01  D2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 2 PIC X(3) VALUE K2.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1 R2
           GENERATE D1
           GENERATE D2
           TERMINATE R1 R2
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
           DISPLAY "[" W-LINE (1) (1:4) "]"
           DISPLAY "[" W-LINE (2) (1:4) "]"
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
