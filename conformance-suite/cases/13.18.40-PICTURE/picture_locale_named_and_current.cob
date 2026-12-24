*>--- conformance-case
*> id: picture_locale_named_and_current
*> rules: [GR-13.18.40.5-11, 2002-GR-13.16.38.4-11, 2014-GR-13.18.40.4-11]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> A picture with locale-name-1 is edited by that locale whatever is current; one without a name follows the current
*> locale at the time of the edit, so only F changes after SET LOCALE.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCCUR.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE USA IS "en-US"
    LOCALE GER IS "de-DE".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC Z(5).99 LOCALE USA SIZE 10.
01 F PIC +Z(5).99 LOCALE SIZE 12.
01 M PIC S9(5)V99.
PROCEDURE DIVISION.
    SET LOCALE LC_MONETARY TO USA
    MOVE 1234.5 TO C F DISPLAY "[" C "][" F "]"
    SET LOCALE LC_MONETARY TO GER
    MOVE 1234.5 TO C F DISPLAY "[" C "][" F "]"
    MOVE F TO M IF M = 1234.5 DISPLAY "de-edited" END-IF
    STOP RUN.
