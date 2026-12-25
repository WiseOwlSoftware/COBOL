*>--- conformance-case
*> id: exact_fit_raises_no_overflow_condition
*> rules: [GR-14.6.13.1.6-T13.93, 2014-GR-14.6.12.1.5-T14.68, 2002-GR-14.5.12.1.5-T14.57,
*>    GR-14.6.13.1.6-T13.94, 2014-GR-14.6.12.1.5-T14.69, 2002-GR-14.5.12.1.5-T14.58]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.6.13.1.6, Table 13 (§2014:14.6.12.1.5 and §2002:14.5.12.1.5, Table 14): EC-OVERFLOW-STRING is the "STRING overflow
*> condition" and EC-OVERFLOW-UNSTRING the "UNSTRING overflow condition". Checking is on for both. The STRING statement fills
*> its receiving item exactly and no character is left; the UNSTRING statement uses all its receiving items and has examined
*> every character. So no condition exists: the USE procedure does not run and there is no last exception status.
*> Fails if a full receiving item, or the use of the last receiving item, is taken for an overflow.
>>TURN EC-OVERFLOW-STRING CHECKING ON
>>TURN EC-OVERFLOW-UNSTRING CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EXFITOVF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R4 PIC X(4) VALUE "----".
01 SRC PIC X(5) VALUE "EF,GH".
01 U1 PIC X(2) VALUE "--".
01 U2 PIC X(2) VALUE "--".
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-OVERFLOW.
D-P.
    DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    STRING "AB" "CD" DELIMITED BY SIZE INTO R4
    DISPLAY "STRING " R4
    PERFORM SHOW-IT
    UNSTRING SRC DELIMITED BY "," INTO U1 U2
    DISPLAY "UNSTRING " U1 " " U2
    PERFORM SHOW-IT
    STOP RUN.
SHOW-IT.
    IF FUNCTION EXCEPTION-STATUS = SPACES
        DISPLAY "NO EXCEPTION"
    ELSE
        DISPLAY "AN EXCEPTION"
    END-IF.
