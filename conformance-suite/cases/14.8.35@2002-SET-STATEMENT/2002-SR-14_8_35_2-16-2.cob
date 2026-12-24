*>--- conformance-case
*> id: 2002-SR-14_8_35_2-16-2
*> rules: [2002-SR-14.8.35.2-16, 2014-SR-14.9.35.2-16, SR-14.9.39.3-16]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.35.2 SR16: "HIGHLIGHT and LOWLIGHT shall not both be specified in the same SET statement." A refusal: one
*> SET statement has HIGHLIGHT and LOWLIGHT. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:14.9.35.2 SR16, §2023:14.9.39.3 SR16.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRSETHL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    SET SCR-F ATTRIBUTE HIGHLIGHT ON LOWLIGHT ON
    DISPLAY "ACCEPTED"
    STOP RUN.
