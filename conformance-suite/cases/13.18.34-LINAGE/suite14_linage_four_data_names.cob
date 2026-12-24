      *>--- conformance-case
      *> id: suite14_linage_four_data_names
      *> rules: [SR-13.18.34.3-1, 2014-SR-13.18.34.2-1]
      *> accept: {from: 2014}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.34.2 SR1: "Data-name-1, data-name-2, data-name-3,
      *> and data-name-4 shall not be subscripted."
      *> Each of the four operands of the LINAGE clause is an
      *> unsubscripted data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1BF50C5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "W1BF50C5F" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS NA LINES
               WITH FOOTING AT NB
               LINES AT TOP NC
               LINES AT BOTTOM ND.
       01  F-REC PIC X.
       WORKING-STORAGE SECTION.
       01 T.
          05 N PIC 99 OCCURS 4.
       01 NA PIC 99 VALUE 5.
       01 NB PIC 99 VALUE 4.
       01 NC PIC 99 VALUE 1.
       01 ND PIC 99 VALUE 1.
       01 FS PIC XX.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "01010101" TO T
           OPEN OUTPUT F
           IF FS NOT = "00" DISPLAY "OPEN " FS STOP RUN END-IF
           MOVE "A" TO F-REC
           WRITE F-REC AFTER ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO E
           DISPLAY E
           CLOSE F
           STOP RUN.
