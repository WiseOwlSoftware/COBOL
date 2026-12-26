*>--- conformance-case
*> id: flag_85_second_statement_control
*> rules: [2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_second_statement: the same program, where a directive between the two statements turns
*> NUMVAL off (§2002:7.2.11.3 GR2, §2014:7.3.12.3 GR2), so that nothing is flagged at the marked line.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85SSC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N1 PIC 999.
01 N2 PIC 999.
01 N-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "START"
>>FLAG-85 NUMVAL ON
    COMPUTE N1 = FUNCTION NUMVAL ("12")
>>FLAG-85 NUMVAL OFF
    COMPUTE N2 = FUNCTION NUMVAL ("34") *> <<
    MOVE N1 TO N-E
    DISPLAY N-E
    MOVE N2 TO N-E
    DISPLAY N-E
    STOP RUN.
