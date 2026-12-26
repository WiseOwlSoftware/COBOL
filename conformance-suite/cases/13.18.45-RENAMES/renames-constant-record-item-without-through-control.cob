*>--- conformance-case
*> id: renames-constant-record-item-without-through-control
*> rules: [SR-13.18.45.3-6, 2014-SR-13.18.45.2-6]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of renames-constant-record-item-without-through: the same program
*> with R described without the CONSTANT RECORD clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2RENC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R.
   05 G.
      10 A PIC X(2) VALUE "AB".
   05 B PIC X(2) VALUE "CD".
66 X1 RENAMES A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
