*>--- conformance-case
*> id: pb8226-locale-name-without-locale
*> rules: [2002-GR-8.4.1-p2, 2014-GR-8.4.1-p2, GR-8.4.2.1-p2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8226. A locale-name as argument-2 of NUMVAL-C, where the word LOCALE is missing before it. The rule is "a statement
*> shall contain a reference that uniquely identifies that resource" (§2002:8.4.1, §2014:8.4.1, §2023:8.4.2.1), and the word
*> identifies no data item. The message says what the SPECIAL-NAMES paragraph declares it as, not that nothing declares it. The
*> control is pb8226_special_names_in_their_positions.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8226A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LA IS "en_US".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
01 N PIC 9(4)V99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE N = FUNCTION NUMVAL-C(X LA)
    STOP RUN.
