*>--- conformance-case
*> id: 2002-GR-8_2_1-p1
*> rules: [2002-GR-8.2.1-p1]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.2.1 p1: "These and other relevant locale fields are defined in ISO/IEC 9945-2". The values are those of a
*> locale, and which locales exist is the implementor's (§2002:12.2.6.3 GR5). WiseOwl COBOL's determination
*> (docs/conformance/4/LOCALE.md): d_fmt and t_fmt come from the host's locale data. The run has the invariant locale as
*> the user and the system default, whose formats give month, day and year with slashes and a time of 24 hours. The row
*> is ruled implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCFLD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-DATE PIC X(20) VALUE SPACES.
01 WS-TIME PIC X(20) VALUE SPACES.
PROCEDURE DIVISION.
MAIN-PARA.
    SET LOCALE LC_ALL TO SYSTEM-DEFAULT
    MOVE FUNCTION LOCALE-DATE ("20020115") TO WS-DATE
    MOVE FUNCTION LOCALE-TIME ("133000") TO WS-TIME
    DISPLAY "[" WS-DATE "]"
    DISPLAY "[" WS-TIME "]"
    STOP RUN.
