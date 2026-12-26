*>--- conformance-case
*> id: pb458-set-size-literal-over-limit-bare-control
*> rules: [SR-14.9.39.3-34]
*> accept: {from: 2023}
*> requires: [A.4.5]
*> source-format: free
*>---
*> The control of pb458-set-size-literal-over-limit-bare: integer-2 is the maximum size of data-name-3.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB458N3C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC X DYNAMIC LENGTH LIMIT IS 8.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "ABC" TO D
    SET D TO 8
    DISPLAY "DONE"
    STOP RUN.
