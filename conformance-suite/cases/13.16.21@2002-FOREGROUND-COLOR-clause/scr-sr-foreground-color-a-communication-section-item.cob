*>--- conformance-case
*> id: scr-sr-foreground-color-a-communication-section-item
*> rules: [2002-SR-13.16.21.2-1]
*> flag: {kind: syntax, at: [2002]}
*> control: scr-sr-foreground-color-a-communication-section-item-control
*> requires: [A.4.2, communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:13.16.21.2 SR1: "Identifier-1 shall be described in the file, working-storage, local-storage, or linkage
*> section as an unsigned integer data item." A refusal: the FOREGROUND-COLOR clause names CD-X, an unsigned integer
*> that the communication section describes. Nothing else in the program is wrong. The later texts have no
*> communication section. A compiler that accepts it fails.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX024.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9 VALUE 1.
COMMUNICATION SECTION.
CD  CD-O FOR OUTPUT.
01  CD-R.
    05  CD-X PIC 9.
    05  FILLER PIC X(22).
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 FOREGROUND-COLOR CD-X VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
