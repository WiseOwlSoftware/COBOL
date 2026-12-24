*>--- conformance-case
*> id: pb7919_locale_name_cd
*> rules: [FMT-12.3.7.2, SR-8.3.2.1-1, 2014-FMT-12.3.6.1]
*> accept: {from: 2014}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> §2014:8.9 and §2023:8.9 no longer list CD, so it is a user-defined word and may be locale-name-1 of §2023:12.3.7.2. It
*> names the locale LF names, so the two references to LOCALE-DATE return one value.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7919CD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE CD IS "fr-FR"
    LOCALE LF IS "fr-FR".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC X(8) VALUE "20231231".
PROCEDURE DIVISION.
    IF FUNCTION LOCALE-DATE(D CD) = FUNCTION LOCALE-DATE(D LF) DISPLAY "SAME" ELSE DISPLAY "DIFFERENT" END-IF.
    STOP RUN.
