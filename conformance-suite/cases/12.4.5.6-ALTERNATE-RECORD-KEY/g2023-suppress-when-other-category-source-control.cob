*>--- conformance-case
*> id: g2023-suppress-when-other-category-source-control
*> rules: [SR-12.4.5.6.3-7]
*> accept: {from: 2023}
*> requires: [A.3-40]
*> source-format: free
*>---
*> §2023:12.4.5.6.3 SR7: literal-1 "shall be of the same category as data-name-1 or data-name-2". The control of
*> g2023-suppress-when-other-category-source: the literal is alphanumeric, as the items of the key AK are.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUPOCSK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SUPOCSK.dat"
        ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS R-KEY
        ALTERNATE RECORD KEY IS AK SOURCE IS R-A1 R-A3 SUPPRESS WHEN "5".
DATA DIVISION.
FILE SECTION.
FD F.
01 R.
   05 R-KEY PIC X(2).
   05 R-A1  PIC X(3).
   05 R-A2  PIC X(3).
   05 R-A3  PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F CLOSE F
    DISPLAY "DONE"
    STOP RUN.
