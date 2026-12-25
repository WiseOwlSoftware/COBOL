*>--- conformance-case
*> id: flag_85_numval_c
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_numval_c_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 g: "The NUMVAL and NUMVAL-C intrinsic functions
*> shall be flagged." GR4 a: "ALL: All of the options apply." The
*> function here is NUMVAL-C, the directive says ALL.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85NVC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "NUMVAL-C"
>>FLAG-85 ALL
    COMPUTE NV = FUNCTION NUMVAL-C ("34") *> <<
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
