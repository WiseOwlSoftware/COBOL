*>--- conformance-case
*> id: flag_14_status_07_under_the_option_of_04
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4: "The word or words following FLAG-14 indicate the syntax to be diagnosed". f: "I-O-STATUS-07. A
*> reference to a data item specified in a FILE STATUS clause that specifies '07' shall be flagged." e: I-O-STATUS-04 does
*> the same for a test for '04'.
*> The option of the '04' alone is on, and the item is compared with '07', which another option names.
*> The control of flag_14_status_07_under_its_own_option, which fails when the
*> marked line is flagged here too.
IDENTIFICATION DIVISION.
PROGRAM-ID. F14ST47.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "f14st47.dat" FILE STATUS IS W-FS.
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-R PIC X(2).
WORKING-STORAGE SECTION.
01 W-FS PIC XX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
>>FLAG-14 I-O-STATUS-04 ON
    IF W-FS = "07" *> <<
        DISPLAY "EQUAL"
    ELSE
        DISPLAY "NOT EQUAL"
    END-IF
    CLOSE F1
    STOP RUN.
