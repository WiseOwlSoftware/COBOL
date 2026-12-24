      *>--- conformance-case
      *> id: suite14_format_boolean_literal
      *> rules: [GR-13.18.24.4-2, 2014-GR-13.18.24.3-2]
      *> accept: {from: 2014}
      *> requires: [A.4.8, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.24.3 GR2: "a literal is specified in the FROM
      *> phrase, an implicit data description entry that describes the
      *> literal is the data description entry"
      *> The file has no record description entry and the WRITE
      *> statements take boolean literals: the implicit entries 01 PIC
      *> 1(3) and 01 PIC 1(5) format them, and the entries of the INTO
      *> items of the same descriptions restore them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1O6NDK9.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "W1O6NDK9F" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
           FORMAT CHARACTER BIT DATA.
       WORKING-STORAGE SECTION.
       01 B-3 PIC 1(3) USAGE DISPLAY.
       01 B-5 PIC 1(5) USAGE DISPLAY.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           IF FS NOT = "00" DISPLAY "OPEN " FS STOP RUN END-IF
           WRITE FILE F FROM B"101"
           WRITE FILE F FROM B"10110"
           CLOSE F
           OPEN INPUT F
           READ F INTO B-3 AT END DISPLAY "END" END-READ
           IF B-3 = B"101" DISPLAY "THREE" END-IF
           READ F INTO B-5 AT END DISPLAY "END" END-READ
           IF B-5 = B"10110" DISPLAY "FIVE" END-IF
           CLOSE F
           STOP RUN.
