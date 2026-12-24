*>--- conformance-case
*> id: 2002-SR-12_2_6_2-25
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR25: "Data-name-1 shall be described in the working-storage or local-storage section as either an
*> elementary unsigned integer of 6 digits described implicitly or explicitly as usage display, or an alphanumeric group
*> item consisting of two elementary unsigned integers of 3 digits described implicitly or explicitly as usage display."
*> The legal side: the CURSOR clause names an elementary item of 6 digits in one program and a group of two items of 3
*> digits in the other. A compiler that refuses one of the two forms fails. The tests 2002-SR-12_2_6_2-25-2,
*> 2002-SR-12_2_6_2-25-3 and 2002-SR-12_2_6_2-25-4 hold the refusals.
*> The later texts have the same rule: §2014:12.3.6.2 SR29, §2023:12.3.7.3 SR29.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURLEG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS PIC 9(6).
01  CUR-TXT PIC X(6).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE 12034 TO CUR-POS
    MOVE CUR-POS TO CUR-TXT
    DISPLAY "[" CUR-TXT "]"
    CALL "CURLEG2"
    STOP RUN.
END PROGRAM CURLEG.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURLEG2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-GRP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-GRP.
    05  CUR-L PIC 9(3) USAGE DISPLAY.
    05  CUR-C PIC 9(3).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE 12 TO CUR-L
    MOVE 34 TO CUR-C
    DISPLAY "[" CUR-GRP "]"
    EXIT PROGRAM.
END PROGRAM CURLEG2.
