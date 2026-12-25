*>--- conformance-case
*> id: set_locale_each_category
*> rules: [2002-FMT-14.8.35.1, 2014-FMT-14.9.35.1, FMT-14.9.39.2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:14.9.39.2 (§2014:14.9.35.1, §2002:14.8.35.1), the format for a locale: SET LOCALE with USER-DEFAULT or
*> one or more of LC_ALL, LC_COLLATE, LC_CTYPE, LC_MESSAGES, LC_MONETARY, LC_NUMERIC and LC_TIME, TO a locale-
*> name, USER-DEFAULT or SYSTEM-DEFAULT. Each category is written.
*> A compiler that lacks a word does not translate the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLEC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L-1 IS SUITE-LOCALE.
PROCEDURE DIVISION.
M-P.
    SET LOCALE LC_CTYPE TO L-1
    SET LOCALE LC_MESSAGES TO L-1
    SET LOCALE LC_MONETARY TO L-1
    SET LOCALE LC_NUMERIC TO L-1
    SET LOCALE LC_COLLATE TO USER-DEFAULT
    SET LOCALE LC_TIME TO SYSTEM-DEFAULT
    SET LOCALE LC_ALL TO L-1
    DISPLAY "EACH CATEGORY SET"
    STOP RUN.
