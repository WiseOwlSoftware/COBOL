*>--- conformance-case
*> id: 2002-GR-7_2_11_3-3-off
*> rules: [2002-GR-7.2.11.3-3]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> §2002:7.2.11.3 GR3: OFF disables flagging for the selected option.
*> The DIVIDE is flagged (the control of the warning mechanism), while
*> the NUMVAL reference after NUMVAL OFF is not. A suite case states
*> the warning that appears; that the NUMVAL line draws none is
*> asserted by Flag85DirectiveTests.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F853.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DA PIC S99 VALUE 7.
01 DB PIC S99 VALUE 2.
01 DQ PIC 99.
01 DR PIC 99.
01 NV PIC 999.
01 DQ-E PIC Z9.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
>>FLAG-85 ALL
>>FLAG-85 NUMVAL OFF
    DIVIDE DA BY DB GIVING DQ REMAINDER DR
    MOVE DQ TO DQ-E
    DISPLAY DQ-E
    COMPUTE NV = FUNCTION NUMVAL ("12")
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
