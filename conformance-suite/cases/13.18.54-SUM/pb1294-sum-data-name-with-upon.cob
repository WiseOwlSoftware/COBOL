*>--- conformance-case
*> id: pb1294-sum-data-name-with-upon
*> rules: [SR-13.18.54.3-4, 2014-SR-13.18.54.2-4, 2002-SR-13.16.52.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: sum_addition_times
*> requires: [A.4.11]
*> source-format: free
*>---
*> kb/Work PB1294 - ISO 13.18.54.3 SR4 a): when data-name-1 is specified "The UPON phrase shall not be specified."
*>   cite.py: OK  13.18.54.3 4) a)  (Syntax rules)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1294N4.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "PB1294N4.TXT".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS R.
WORKING-STORAGE SECTION.
01  WS-A PIC 99 VALUE 0.
REPORT SECTION.
RD  R CONTROL IS FINAL.
01  DET TYPE DE LINE PLUS 1.
    05  DA COLUMN 1 PIC 99 SOURCE WS-A.
01  CFF TYPE CF FINAL LINE PLUS 1.
    05  TOT COLUMN 1 PIC 999 SUM DA UPON DET. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
