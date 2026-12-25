*>--- conformance-case
*> id: high_value_in_a_locale
*> rules: [GR-8.3.3.6.4-6, GR-8.3.3.6.4-7, 2014-GR-8.3.1.2.5.3-5, 2002-GR-8.3.1.2.5.3-5, 2014-GR-8.3.1.2.5.3-6,
*>    2002-GR-8.3.1.2.5.3-6]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:8.3.3.6.4 GR6, third paragraph: "When locale category LC_COLLATE is in effect for the program collating sequence,
*> HIGH-VALUES is the character, or multiple-character combination, that has the highest ordinal position in the collating sequence
*> specified by the locale in effect."
*> The program collating sequences are the locale of SUITE-LOCALE. None of the 81 basic characters is greater than HIGH-VALUES
*> there, alphanumeric or national, and none is less than LOW-VALUES. Which character is the highest is the locale's
*> and is not shown.
*> Fails if HIGH-VALUES is the highest character of another sequence, which this one has before a letter,
*> or LOW-VALUES the lowest of another one.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8HVL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS ALPHA FOR NATIONAL IS NALPHA.
SPECIAL-NAMES.
    ALPHABET ALPHA IS LOCALE L1
    ALPHABET NALPHA FOR NATIONAL IS LOCALE L1
    LOCALE L1 IS SUITE-LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(81) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 +-*/=$,;.'()><&:_""".
01 N PIC N(81) VALUE N"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 +-*/=$,;.'()><&:_""".
01 I PIC 9(6).
01 ABOVE PIC 999 VALUE 0.
01 BELOW PIC 999 VALUE 0.
01 E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 81
        IF A(I:1) > HIGH-VALUES ADD 1 TO ABOVE END-IF
        IF N(I:1) > HIGH-VALUES ADD 1 TO ABOVE END-IF
        IF A(I:1) < LOW-VALUES ADD 1 TO BELOW END-IF
        IF N(I:1) < LOW-VALUES ADD 1 TO BELOW END-IF
    END-PERFORM
    MOVE ABOVE TO E
    DISPLAY "ABOVE HIGH-VALUES " E
    MOVE BELOW TO E
    DISPLAY "BELOW LOW-VALUES " E
    STOP RUN.
