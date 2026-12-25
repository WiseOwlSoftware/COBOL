*>--- conformance-case
*> id: classification_phrase_omitted
*> rules: [GR-12.3.6.4-5, 2014-GR-12.3.5.3-5, 2002-GR-12.2.5.3-5,
*>    FMT-12.3.6.2,
*>    2014-FMT-12.3.5.1,
*>    2002-FMT-12.2.5.1]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2014:12.3.5.3 GR5e: "If locale-phrase-1 is not specified, the initial alphanumeric character classification is the
*> character classification associated with the computer's coded character set in effect for alphanumeric characters at
*> runtime." The clause here gives the national classification alone, so no locale is in effect for alphanumeric characters
*> and the class conditions are the ones §2014:8.8.4.1.3.3 GR3 gives in that case: ALPHABETIC is true for the letters A to Z,
*> a to z and space only, ALPHABETIC-UPPER for A to Z and space, ALPHABETIC-LOWER for a to z and space.
*> The classification of a locale is the locale's, so the other arms of the rule show nothing portable.
*> Each line shows ALPHABETIC, ALPHABETIC-UPPER and ALPHABETIC-LOWER as Y or N.
IDENTIFICATION DIVISION.
PROGRAM-ID. CLASSOMI.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    CHARACTER CLASSIFICATION FOR NATIONAL IS SYSTEM-DEFAULT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(26).
01 R PIC X(3).
PROCEDURE DIVISION.
M1.
    MOVE "ABCDEFGHIJKLMNOPQRSTUVWXYZ" TO T
    PERFORM CLASSES
    DISPLAY "UPPER " R
    MOVE "abcdefghijklmnopqrstuvwxyz" TO T
    PERFORM CLASSES
    DISPLAY "LOWER " R
    MOVE "Mixed Letters" TO T
    PERFORM CLASSES
    DISPLAY "MIXED " R
    MOVE SPACES TO T
    PERFORM CLASSES
    DISPLAY "SPACE " R
    MOVE "ABC1" TO T
    PERFORM CLASSES
    DISPLAY "DIGIT " R
    MOVE "ab-c" TO T
    PERFORM CLASSES
    DISPLAY "HYPHEN " R
    STOP RUN.
CLASSES.
    MOVE "NNN" TO R
    IF T IS ALPHABETIC MOVE "Y" TO R (1:1) END-IF
    IF T IS ALPHABETIC-UPPER MOVE "Y" TO R (2:1) END-IF
    IF T IS ALPHABETIC-LOWER MOVE "Y" TO R (3:1) END-IF.
