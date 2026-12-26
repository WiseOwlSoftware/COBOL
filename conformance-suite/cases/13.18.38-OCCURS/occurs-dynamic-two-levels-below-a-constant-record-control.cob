*>--- conformance-case
*> id: occurs-dynamic-two-levels-below-a-constant-record-control
*> rules: [SR-13.18.38.3-33, 2014-SR-13.18.38.2-33]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of occurs-dynamic-two-levels-below-a-constant-record: the same program
*> with a table of fixed capacity.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2CR1C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C CONSTANT RECORD.
   05 G.
      10 T PIC X OCCURS 3 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
