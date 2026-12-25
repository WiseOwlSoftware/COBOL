*>--- conformance-case
*> id: scr-sr-full-with-justified
*> rules: [2002-SR-13.15.2-8, 2014-SR-13.17.2-8, SR-13.17.3-8]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-full-with-justified-control
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.2 SR8: "If the FULL clause is specified, the JUSTIFIED clause shall not be specified." A refusal: one
*> elementary item has both the FULL and the JUSTIFIED clause. Nothing else in the program is wrong. A compiler that
*> accepts it fails.
*> The later texts have the same rule: §2014:13.17.2 SR8, §2023:13.17.3 SR8.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX014.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A FULL JUSTIFIED RIGHT. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
