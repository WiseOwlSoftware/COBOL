*>--- conformance-case
*> id: 2002-GR-8_1_2_1-2
*> rules: [2002-GR-8.1.2.1-2, 2002-GR-8.1.2.1-5]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.1.2.1 GR2: "the implementor shall specify the control functions or other mechanism for distinguishing
*> alphanumeric characters from national characters". §2002:8.1.2.1 GR5: "substitute graphics may be specified by the
*> implementor to replace the characters not represented". WiseOwl COBOL's determination (docs/CONFORMANCE.md
*> 2002-DOC-B.1-23 and 2002-DOC-B.1-24): one coded character set, ISO/IEC 10646, serves the alphanumeric and the
*> national class, so no control function and no substitute graphic exists. An alphanumeric and a national literal of
*> the same characters have the same length and are equal, and the special characters of the repertoire stand for
*> themselves. The row is ruled implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. ONESET.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E-A PIC Z9.
01 E-N PIC Z9.
01 WS-S PIC X(17) VALUE "+-*/=$,;.""()><:&_".
01 WS-N PIC N(17) VALUE N"+-*/=$,;.""()><:&_".
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE FUNCTION LENGTH ("Aé") TO E-A
    MOVE FUNCTION LENGTH (N"Aé") TO E-N
    DISPLAY "LENGTHS" E-A E-N
    IF FUNCTION NATIONAL-OF (WS-S) = WS-N
        DISPLAY "SAME CHARACTERS"
    ELSE
        DISPLAY "NOT THE SAME"
    END-IF
    DISPLAY WS-S
    STOP RUN.
