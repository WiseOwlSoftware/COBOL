*>--- conformance-case
*> id: flag_85_second_statement
*> rules: [2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_second_statement_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR2 (§2014:7.3.12.3 GR2): "If ON is explicitly or implicitly specified for an option, the warning
*> mechanism is enabled for that option for all text that follows". Two statements that reference NUMVAL follow the
*> directive, and the second, the marked one, is flagged like the first. The control turns the option off between them.
*> Fails if the compiler gives its warning once for a directive, at the first statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85SS.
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
    COMPUTE N2 = FUNCTION NUMVAL ("34") *> <<
    MOVE N1 TO N-E
    DISPLAY N-E
    MOVE N2 TO N-E
    DISPLAY N-E
    STOP RUN.
