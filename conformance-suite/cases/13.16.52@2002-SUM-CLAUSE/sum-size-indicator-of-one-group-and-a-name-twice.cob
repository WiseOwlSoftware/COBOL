      *>--- conformance-case
      *> id: sum-size-indicator-of-one-group-and-a-name-twice
      *> rules: [2002-GR-13.16.52.3-2, 2002-GR-13.16.52.3-7,
      *>    2014-GR-13.18.54.3-2, 2014-GR-13.18.54.3-7, GR-13.18.54.4-2,
      *>    GR-13.18.54.4-7]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.3 GR2 (§2014:13.18.54.3 GR2, §2023:13.18.54.4
      *> GR2): "the sum counter is reset to zero and the size error
      *> indicator is unset at the end of the processing of the report
      *> group in which it is printed". The footing of the first control
      *> group has 60 + 60, too large for two digits, so its size error
      *> indicator is set and the item is filled with spaces (GR4). The
      *> next footing has 5 and prints it.
      *> GR7: "If two or more instances of data-name-1 or identifier-1
      *> specify the same data item, this data item is added into the
      *> sum counter as many times as data-name-1 or identifier-1 is
      *> referenced in the SUM clause." SUM KE KE gives twice 60 + 60 +
      *> 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMGRPS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "sumgrps.txt".
           SELECT CHK ASSIGN TO "sumgrps.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  C PIC 9 VALUE 1.
       01  K PIC 99 VALUE 60.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I PIC 999 VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROLS ARE FINAL C.
       01  D TYPE DETAIL LINE PLUS 1.
           03  KE COLUMN 1 PIC 99 SOURCE K.
       01  F TYPE CONTROL FOOTING C LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "C".
           03  COLUMN 3 PIC 99 SUM K.
       01  T TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "T".
           03  COLUMN 3 PIC 999 SUM KE KE.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R
           GENERATE D
           GENERATE D
           MOVE 2 TO C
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
