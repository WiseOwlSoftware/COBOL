      *>--- conformance-case
      *> id: initiate_unsets_the_size_error_indicator
      *> rules: [GR-14.9.21.4-1, 2014-GR-14.9.20.3-1,
      *>    2002-GR-14.8.20.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.21.4 GR1a: INITIATE sets every sum counter to zero
      *> and unsets its size error indicator. S-CTR has two digits and
      *> is printed only by DET-S, so only a GENERATE DET-S or an
      *> INITIATE unsets the indicator (§2023:13.18.54.4 GR2).
      *> A: 60 and 60 do not fit, the indicator is set, and printing
      *> S-CTR sets EC-REPORT-SUM-SIZE to exist (§2023:13.18.54.4 GR4):
      *> the USE procedure displays its line and execution resumes after
      *> the statement.
      *> B: the same two additions, but DET-S is not generated before
      *> TERMINATE. The next INITIATE unsets the indicator. One addition
      *> of 5 gives 5, and printing it sets no condition.
      *> Checking is on only for the two GENERATE DET-S statements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INISIZE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "inisize.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  N   PIC 99 VALUE 60.
       01  S-E PIC Z9.
       REPORT SECTION.
       RD  R.
       01  DET-A TYPE DETAIL LINE PLUS 1.
           02 COLUMN 1 PIC 99 SOURCE N.
       01  DET-S TYPE DETAIL LINE PLUS 1.
           02 S-CTR COLUMN 1 PIC 99 SUM N UPON DET-A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-SUM-SIZE.
       D-P.
           DISPLAY "EC-REPORT-SUM-SIZE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           DISPLAY "A"
           INITIATE R
           GENERATE DET-A
           GENERATE DET-A
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
           GENERATE DET-S
       >>TURN EC-REPORT-SUM-SIZE CHECKING OFF
           GENERATE DET-A
           GENERATE DET-A
           TERMINATE R
           DISPLAY "B"
           INITIATE R
           MOVE 5 TO N
           GENERATE DET-A
           MOVE S-CTR TO S-E
           DISPLAY S-E
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
           GENERATE DET-S
       >>TURN EC-REPORT-SUM-SIZE CHECKING OFF
           TERMINATE R
           CLOSE PRT
           DISPLAY "END"
           STOP RUN.
