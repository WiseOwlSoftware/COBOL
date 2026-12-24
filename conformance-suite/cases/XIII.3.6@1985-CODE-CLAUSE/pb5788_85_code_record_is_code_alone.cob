      *>--- conformance-case
      *> id: pb5788_85_code_record_is_code_alone
      *> rules: [1985-GR-XIII.3.6.4-2]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB5788. XIII.3.6.4 GR2: "The positions occupied by
      *> literal-1 are not included in the description of the print
      *> line, but are included in the logical record size." The FD's
      *> records are of 6 characters: the code takes 2 and leaves 4,
      *> and the print line is COLUMN 1 PIC X(4), just as long.
      *>   Not in the description of the line: COLUMN 1 is the first
      *>   position after the code, so AB and WXYZ stand together and
      *>   neither covers the other.
      *>   In the record size: 2 + 4 = 6 fit the record, so the line is
      *>   whole.
      *> The implementor defines the record structure of the file
      *> (XIII.3.2.4 GR2), so the file is read one character at a time
      *> and the test counts how often ABWXYZ stands together: 2, once
      *> for each GENERATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5788C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5788C.DAT".
           SELECT IN-FILE ASSIGN TO "PB5788C.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 6 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LAST PIC X(6) VALUE SPACES.
       01  WS-SHIFT PIC X(5).
       01  WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-CHARACTER
               END-READ
           END-PERFORM.
           CLOSE IN-FILE.
           MOVE WS-N TO WS-N-E.
           DISPLAY "LINES " WS-N-E.
           STOP RUN.
       TAKE-CHARACTER.
           MOVE WS-LAST(2:5) TO WS-SHIFT.
           MOVE WS-SHIFT TO WS-LAST.
           MOVE IN-REC TO WS-LAST(6:1).
           IF WS-LAST = "ABWXYZ"
               ADD 1 TO WS-N
           END-IF.
