      *>--- conformance-case
      *> id: sum_size_indicator_stays_set_by_a_later_addition
      *> rules: [2002-GR-13.16.52.3-2, 2014-GR-13.18.54.3-2,
      *>    GR-13.18.54.4-2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.3 GR2 (§2014:13.18.54.3 GR2, §2023:13.18.54.4
      *> GR2): after INITIATE "the size error indicator is unset at the
      *> end of the processing of the report group in which it is
      *> printed". The additions of the three GENERATE statements are
      *> 60, 60 and 5. The second does not fit in two digits and sets
      *> the indicator; the third fits, but no text lets an addition
      *> unset it. So the item of two digits is filled with spaces
      *> (GR4), and the one of three digits beside it prints 125.
      *> Fails if each addition gives the indicator its own result:
      *> the item then prints 65.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMSTAY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "sumstay.txt".
           SELECT CHK ASSIGN TO "sumstay.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  K PIC 99 VALUE 60.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I PIC 999 VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  D TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC 99 SOURCE K.
       01  T TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "T".
           03  COLUMN 3 PIC 99 SUM K.
           03  COLUMN 6 PIC 999 SUM K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R
           GENERATE D
           GENERATE D
           MOVE 5 TO K
           GENERATE D
           TERMINATE R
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
               IF WS-I NOT > 8 MOVE CHK-REC TO WS-LINE (WS-I:1) END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES DISPLAY "[" WS-LINE "]" END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.
