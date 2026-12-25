      *>--- conformance-case
      *> id: suite02_sum_counter_digits_and_size_error
      *> rules: [2002-GR-13.16.52.3-1, 2014-GR-13.18.54.3-1,
      *>    GR-13.18.54.4-1, 2002-GR-13.16.52.3-4]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.3 GR1 (§2014:13.18.54.3 GR1,
      *> §2023:13.18.54.4 GR1): each entry has an independent sum
      *> counter and size error indicator, the counter has the
      *> digits of the PICTURE clause of the entry "excluding
      *> insertion editing characters", and it "is signed, whether
      *> or not the corresponding PICTURE clause has an operational
      *> sign". A size error leaves the counter as it was, and its
      *> item is filled with spaces.
      *> WS-P is -3 and then 5: 02, where an unsigned counter gives
      *> 08. WS-Q is 5 two times: 10 with two digits, and a size
      *> error with one digit, which touches the entry with one
      *> digit only. WS-R is 50 two times: 9,9 has two digits, a
      *> size error, and 9,99 has three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SCD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02SCDR".
           SELECT CHK ASSIGN TO "S02SCDR".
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
       01  WS-P PIC S9.
       01  WS-Q PIC 9 VALUE 5.
       01  WS-R PIC 99 VALUE 50.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           03  COLUMN 1  PIC 99   SUM WS-P.
           03  COLUMN 4  PIC 99   SUM WS-Q.
           03  COLUMN 7  PIC 9    SUM WS-Q.
           03  COLUMN 9  PIC 99   SUM WS-Q.
           03  COLUMN 12 PIC 9,9  SUM WS-R.
           03  COLUMN 16 PIC 9,99 SUM WS-R.
           03  COLUMN 21 PIC XX   VALUE "ZZ".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           MOVE -3 TO WS-P
           GENERATE D1
           MOVE 5 TO WS-P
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
           DISPLAY "[" W-LINE (3) (1:22) "]"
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
