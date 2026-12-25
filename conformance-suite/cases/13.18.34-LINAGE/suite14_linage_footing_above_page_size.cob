      *>--- conformance-case
      *> id: suite14_linage_footing_above_page_size
      *> rules: [GR-13.18.34.4-6, 2014-GR-13.18.34.3-6,
      *>    2002-GR-13.16.32.3-6, GR-13.18.34.4-3,
      *>    2014-GR-13.18.34.3-3, 2002-GR-13.16.32.3-3,
      *>    2014-GR-14.6.12.1.5-T14.41, GR-14.6.13.1.6-T13.55,
      *>    GR-13.18.34.4-7, 2014-GR-13.18.34.3-7,
      *>    2002-GR-13.16.32.3-7, 2002-GR-14.5.12.1.5-T14.31]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:13.18.34.3 GR6: "The footing start shall be greater than
      *> zero and not greater than the page size."
      *> The footing start 6 is greater than the page size 5 when the
      *> OPEN statement completes, so EC-I-O-LINAGE exists. Execution
      *> continues with the statement that follows, where
      *> LINAGE-COUNTER is zero. A footing start equal to the page size
      *> is permitted, and LINAGE-COUNTER is one.
       >>TURN EC-I-O-LINAGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W2UL6CW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "W2UL6CWF" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS SZ LINES WITH FOOTING AT FT.
       01  F-REC PIC X.
       WORKING-STORAGE SECTION.
       01 SZ PIC 99 VALUE 5.
       01 FT PIC 99 VALUE 6.
       01 FS PIC XX.
       01 E PIC Z9.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-I-O-LINAGE FILE F.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE LINAGE-COUNTER TO E
           DISPLAY "OPENED" E
           CLOSE F
           MOVE 5 TO FT
           OPEN OUTPUT F
           IF FS NOT = "00" DISPLAY "OPEN " FS STOP RUN END-IF
           MOVE LINAGE-COUNTER TO E
           DISPLAY "EQUAL" E
           CLOSE F
           STOP RUN.
