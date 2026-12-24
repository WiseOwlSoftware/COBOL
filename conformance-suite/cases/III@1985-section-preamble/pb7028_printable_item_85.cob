      *>--- conformance-case
      *> id: pb7028_printable_item_85
      *> rules: [1985-GR-III.2-p223]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> output-file: {name: pb7028prt.txt, expected: pb7028_printable_item_85.exp}
      *>---
      *> kb/Work PB7028: §1985:III.2 p223 (cite.py: OK): "Printable
      *> Item. A data item, the extent and contents of which are
      *> specified by an elementary report entry. This elementary report
      *> entry contains a COLUMN NUMBER clause, a PICTURE clause, and a
      *> SOURCE, SUM, or VALUE clause."
      *> The detail group DETL has two elementary entries of that form:
      *> COLUMN NUMBER 3 PIC X(3) SOURCE WA (WA holds ABCDE) and COLUMN
      *> NUMBER 7 PIC XX VALUE "ZZ". The extent of each is its PICTURE
      *> size (so ABCDE shows as ABC) and its position is its column,
      *> so the single line of the report has positions 1-2 spaces,
      *> 3-5 ABC, 6 space and 7-8 ZZ.
      *> Derivation: the report file's one line is "  ABC ZZ".
      *> How it can fail: a compiler that places an item at the wrong
      *> column, takes its extent from the source item instead of its
      *> PICTURE, or omits the VALUE item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028PRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "pb7028prt.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WA PIC X(5) VALUE "ABCDE".
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20.
       01  DETL TYPE DETAIL.
           05  LINE 1.
               10  COLUMN 3 PIC X(3) SOURCE WA.
               10  COLUMN 7 PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRTF.
           INITIATE RPT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE PRTF.
           DISPLAY "RAN".
           STOP RUN.
