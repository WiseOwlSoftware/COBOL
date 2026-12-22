*>--- conformance-case
*> id: 2002-GR-7_2_11_3-1-numval
*> rules: [2002-GR-7.2.11.3-1, 2014-GR-7.3.12.3-1, 2014-DOC-A.1-73]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> §2002:7.2.11.3 GR1: the implementor shall provide a warning
*> mechanism that flags the incompatibilities of the selected option.
*> With >>FLAG-85 NUMVAL in force the NUMVAL reference is flagged (GR4
*> g) and the program still displays 12. The message form is the
*> implementor's (§2002:1); WiseOwl's names the directive and option.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F851.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
>>FLAG-85 NUMVAL
    COMPUTE NV = FUNCTION NUMVAL ("12")
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
