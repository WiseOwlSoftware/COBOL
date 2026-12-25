*>--- conformance-case
*> id: 2002-GR-7_2_11_3-1-numval
*> rules: [2002-GR-7.2.11.3-1, 2014-GR-7.3.12.3-1, 2002-GR-7.2.11.3-4,
*>    2014-GR-7.3.12.3-4, 2014-DOC-A.1-73]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_numval_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR1: "The implementor shall provide a warning
*> mechanism that flags the incompatibilities potentially affecting
*> existing programs for the selected option". GR4 g: "The NUMVAL and
*> NUMVAL-C intrinsic functions shall be flagged." ON is implied (GR2).
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F851.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "NUMVAL"
>>FLAG-85 NUMVAL
    COMPUTE NV = FUNCTION NUMVAL ("12") *> <<
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
