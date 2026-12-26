*>--- conformance-case
*> id: 2002-SR-13_16_4_2-1-3
*> rules: [2002-SR-13.16.4.2-1, 2014-SR-13.18.4.2-1, SR-13.18.4.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: 2002-SR-13_16_4_2-1-3-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.4.2 SR1: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an unsigned integer data item." A refusal: the item of the BACKGROUND-COLOR clause is unsigned and has
*> a decimal position, so it is no integer. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.4.2 SR1, §2023:13.18.4.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX026.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9V9 VALUE 1.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 BACKGROUND-COLOR WS-N VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
