*>--- conformance-case
*> id: 2002-GR-14_5_12_1_5-T14_42
*> rules: [2002-GR-14.5.12.1.5-T14.42, 2014-GR-14.6.12.1.5-T14.52, GR-14.6.13.1.6-T13.68]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.12.1.5 Table 14 row 42: EC-LOCALE-MISSING, category Fatal, "The specified locale is not available".
*> §2002:14.8.28.3 GR1: "If exception-name-1 is specified, the associated exception condition is raised". RAISE raises
*> the condition without a locale, so no locale of an implementation is named or used. The declarative for the name
*> runs, and EXCEPTION-STATUS holds the name. The declarative ends normally, and because the condition is fatal the run
*> unit then ends abnormally (§2002:14.5.12.1.2 GR2): the last DISPLAY does not run. A compiler that does not know the
*> name, that gives another name, or that takes the condition as nonfatal and goes on, prints other lines. What the test
*> does not show is the condition raised by a locale that is absent.
*> The later texts have the same rule: §2014:14.6.12.1.5 Table 14 row 52, §2023:14.6.13.1.6 Table 13 row 68.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCMISS2.
PROCEDURE DIVISION.
>>TURN EC-LOCALE-MISSING CHECKING ON
DECLARATIVES.
LOC-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
LOC-ERR-PARA.
    IF FUNCTION EXCEPTION-STATUS = "EC-LOCALE-MISSING"
        DISPLAY "DECLARATIVE: EC-LOCALE-MISSING"
    ELSE
        DISPLAY "DECLARATIVE: ANOTHER STATUS"
    END-IF.
END DECLARATIVES.
MAIN-LOGIC SECTION.
MAIN-PARA.
    DISPLAY "BEFORE"
    RAISE EXCEPTION EC-LOCALE-MISSING
    DISPLAY "CONTINUED: THE CONDITION WAS NOT FATAL"
    STOP RUN.
