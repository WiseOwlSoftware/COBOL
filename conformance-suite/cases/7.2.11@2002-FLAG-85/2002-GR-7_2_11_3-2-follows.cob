*>--- conformance-case
*> id: 2002-GR-7_2_11_3-2-follows
*> rules: [2002-GR-7.2.11.3-2]
*> accept: [2002]
*> source-format: free
*>---
*> §2002:7.2.11.3 GR2: ON, explicit or implicit, enables the option for
*> all text that follows until a FLAG-85 directive turns off all
*> options or that option. ALL enables every option, then NUMVAL OFF
*> ends NUMVAL only, so the later DIVIDE ... REMAINDER with a signed
*> dividend and an unsigned quotient (GR4 d) is still flagged.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F852.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DA PIC S99 VALUE 7.
01 DB PIC S99 VALUE 2.
01 DQ PIC 99.
01 DR PIC 99.
01 DQ-E PIC Z9.
01 DR-E PIC Z9.
PROCEDURE DIVISION.
>>FLAG-85 ALL
>>FLAG-85 NUMVAL OFF
    DISPLAY "X"
    DIVIDE DA BY DB GIVING DQ REMAINDER DR
    MOVE DQ TO DQ-E
    DISPLAY DQ-E
    MOVE DR TO DR-E
    DISPLAY DR-E
    STOP RUN.
