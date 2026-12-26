*>--- conformance-case
*> id: 2002-SR-13_16_14_2-12-2
*> rules: [2002-SR-13.16.14.2-12, 2014-SR-13.18.14.2-12, SR-13.18.14.3-12]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: 2002-SR-13_16_14_2-12-2-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:13.16.14.2 SR12: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an elementary unsigned integer data item." A refusal: the item of the COLUMN clause is a signed
*> integer. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.14.2 SR12, §2023:13.18.14.3 SR12.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX015.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC S99 VALUE 1.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN WS-N VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
