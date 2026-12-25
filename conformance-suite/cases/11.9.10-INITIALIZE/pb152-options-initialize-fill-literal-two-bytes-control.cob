*>--- conformance-case
*> id: pb152-options-initialize-fill-literal-two-bytes-control
*> rules: [SR-11.9.10.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of pb152-options-initialize-fill-literal-two-bytes:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB152BK.
OPTIONS.
    INITIALIZE ALL TO X"5A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(4).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE".
    STOP RUN.
