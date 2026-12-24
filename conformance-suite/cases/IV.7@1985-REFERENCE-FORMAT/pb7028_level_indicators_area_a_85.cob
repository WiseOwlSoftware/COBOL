      *>--- conformance-case
      *> id: pb7028_level_indicators_area_a_85
      *> rules: [1985-SR-IV.7.4-p4]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> output-file: {name: pb7028lvi.txt, expected: pb7028_level_indicators_area_a_85.exp}
      *>---
      *> kb/Work PB7028: §1985:IV.7.4 p4 (cite.py: OK): "In those
      *> entries that begin with a level indicator, the level
      *> indicator begins in area A, followed by at least one space,
      *> and then followed with the name of the subject of entry and
      *> appropriate descriptive information." "The level indicators
      *> in the Data Division are: CD, FD, RD, and SD."
      *> (§1985:p.III-13, cite.py: OK).
      *> The program writes each of the three level indicators in
      *> character position 8, the first position of area A, followed
      *> by exactly one space and the name: FD RPF, SD SF and RD RPT1.
      *> FD RPF is the report file of the report RPT1, SF is the sort
      *> file of a SORT with an input and an output procedure.
      *> Derivation: the input procedure releases the records 3C and
      *> 1A, the SORT puts them in ascending order of the numeric key
      *> (1 before 3), and the output procedure returns them: 1A, 3C,
      *> then DONE. The report RPT1 has one detail line, the VALUE OK
      *> at column 1, so its file holds OK.
      *> How it can fail: a compiler that needs two spaces after the
      *> level indicator, takes the indicator in position 8 for a
      *> continuation or a comment, or reads the name wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028LVI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb7028lvi.txt".
           SELECT SF ASSIGN TO SORTWRK.
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT1.
       SD SF.
       01  SF-R.
           05  SK PIC 9.
           05  SV PIC X.
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD RPT1 PAGE LIMIT 20.
       01  DETL TYPE DETAIL.
           05  LINE 1.
               10  COLUMN 1 PIC XX VALUE "OK".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS IN-SEC
               OUTPUT PROCEDURE IS OUT-SEC.
           OPEN OUTPUT RPF.
           INITIATE RPT1.
           GENERATE DETL.
           TERMINATE RPT1.
           CLOSE RPF.
           DISPLAY "DONE".
           STOP RUN.
       IN-SEC SECTION.
       IN-P.
           MOVE "3C" TO SF-R.
           RELEASE SF-R.
           MOVE "1A" TO SF-R.
           RELEASE SF-R.
       OUT-SEC SECTION.
       OUT-P.
           RETURN SF AT END GO TO OUT-EXIT.
           DISPLAY SF-R.
           GO TO OUT-P.
       OUT-EXIT.
           EXIT.
