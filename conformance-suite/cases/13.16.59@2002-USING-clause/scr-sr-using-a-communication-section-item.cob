*>--- conformance-case
*> id: scr-sr-using-a-communication-section-item
*> rules: [2002-SR-13.16.59.2-3]
*> flag: {kind: syntax, at: [2002]}
*> control: scr-sr-using-a-communication-section-item-control
*> requires: [A.4.2, communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.59.2 SR3: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." A refusal: the USING clause names CD-X, an alphanumeric data item that the communication section defines
*> (§2002:A.1.1) and that a MOVE statement may send to and receive from the screen item. Nothing else in the program
*> is wrong. A compiler that accepts it fails.
*> The later texts have no communication section.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX113.
DATA DIVISION.
COMMUNICATION SECTION.
CD  CD-O FOR OUTPUT.
01  CD-R.
    05  CD-X PIC X(3).
    05  FILLER PIC X(20).
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING CD-X. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
