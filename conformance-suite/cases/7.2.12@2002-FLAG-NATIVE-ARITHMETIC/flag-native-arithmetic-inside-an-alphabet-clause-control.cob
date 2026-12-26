*>--- conformance-case
*> id: flag-native-arithmetic-inside-an-alphabet-clause-control
*> rules: [2002-SR-7.2.12.2-1, 2014-SR-7.3.13.2-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag-native-arithmetic-inside-an-alphabet-clause: the
*> directive stands between the ALPHABET clause and the CLASS clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. FNAALPHK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A1 IS
    STANDARD-1
>>FLAG-NATIVE-ARITHMETIC OFF *> <<
    CLASS VOWELS IS "A" "E".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X VALUE "E".
PROCEDURE DIVISION.
MAIN-PARA.
    IF W IS VOWELS DISPLAY "VOWEL" END-IF
    STOP RUN.
