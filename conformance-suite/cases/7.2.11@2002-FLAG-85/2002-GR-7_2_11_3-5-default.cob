*>--- conformance-case
*> id: 2002-GR-7_2_11_3-5-default
*> rules: [2002-GR-7.2.11.3-5]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> §2002:7.2.11.3 GR5: without the directive the default for all
*> options is off. The NUMVAL reference and the first DIVIDE precede
*> every FLAG-85 directive and draw nothing; the DIVIDE after
*> >>FLAG-85 ALL is flagged. Flag85DirectiveTests asserts that nothing
*> is flagged without a directive.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F855.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DA PIC S99 VALUE 7.
01 DB PIC S99 VALUE 2.
01 DQ PIC 99.
01 DR PIC 99.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
    COMPUTE NV = FUNCTION NUMVAL ("12")
    DIVIDE DA BY DB GIVING DQ REMAINDER DR
>>FLAG-85 ALL
    DIVIDE DA BY DB GIVING DQ REMAINDER DR
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
