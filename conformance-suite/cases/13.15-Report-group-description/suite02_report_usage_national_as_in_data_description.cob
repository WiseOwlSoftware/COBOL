      *>--- conformance-case
      *> id: suite02_report_usage_national_as_in_data_description
      *> rules: [GR-13.15.4-2, 2002-GR-13.13.3-2, 2014-GR-13.15.3-2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.4 GR2: "the USAGE, PICTURE, BLANK WHEN ZERO
      *> and JUSTIFIED clauses are the same clauses as those that
      *> are described under the general format for a data
      *> description entry". USAGE NATIONAL makes the digits 12 of
      *> PICTURE 99 national characters, so the first line is the
      *> second one, in which the national literal N"12" is
      *> printed.
      *> A compiler that ignores the USAGE clause prints the digits
      *> as alphanumeric characters, whose codes on the medium are
      *> other ones wherever the national character set is not the
      *> alphanumeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RUN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02RUNR".
           SELECT CHK ASSIGN TO "S02RUNR".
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
       01  W-N PIC 99 VALUE 12.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 USAGE NATIONAL SOURCE W-N.
               05  COLUMN PLUS 1 PIC X VALUE "Z".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC N(2) VALUE N"12".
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
               DISPLAY "NATIONAL DIGITS"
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
