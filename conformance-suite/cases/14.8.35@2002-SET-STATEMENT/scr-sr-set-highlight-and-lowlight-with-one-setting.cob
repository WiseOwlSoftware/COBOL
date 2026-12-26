*>--- conformance-case
*> id: scr-sr-set-highlight-and-lowlight-with-one-setting
*> rules: [2002-SR-14.8.35.2-16, 2014-SR-14.9.35.2-16, SR-14.9.39.3-16]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-set-highlight-and-lowlight-with-one-setting-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.35.2 SR16: "HIGHLIGHT and LOWLIGHT shall not both be specified in the same SET statement." A refusal:
*> the SET statement writes HIGHLIGHT and LOWLIGHT before one ON. Nothing else in the program is wrong. A compiler
*> that accepts it fails.
*> The later texts have the same rule: §2014:14.9.35.2 SR16, §2023:14.9.39.3 SR16.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBX072.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    SET SCR-F ATTRIBUTE HIGHLIGHT LOWLIGHT ON *> <<
    DISPLAY "ACCEPTED"
    STOP RUN.
