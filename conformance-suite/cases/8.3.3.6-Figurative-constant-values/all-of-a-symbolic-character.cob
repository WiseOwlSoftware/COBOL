*>--- conformance-case
*> id: all-of-a-symbolic-character
*> rules: [SR-8.3.3.6.3-4, 2014-SR-8.3.1.2.5.2-4, 2002-SR-8.3.1.2.5.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of all-of-a-word-that-is-no-symbolic-character: STAR is specified in the SYMBOLIC CHARACTERS clause, as
*> character 43 of ISO/IEC 646, the asterisk.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8SC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET ISO-SET IS STANDARD-1
    SYMBOLIC CHARACTERS STAR IS 43 IN ISO-SET.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(3).
01 Y PIC X VALUE "a".
PROCEDURE DIVISION.
MAIN-P.
    MOVE ALL STAR TO X.
    DISPLAY X.
    STOP RUN.
