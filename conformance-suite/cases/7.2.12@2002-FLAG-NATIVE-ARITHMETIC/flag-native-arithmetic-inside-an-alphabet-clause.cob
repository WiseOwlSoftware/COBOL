*>--- conformance-case
*> id: flag-native-arithmetic-inside-an-alphabet-clause
*> rules: [2002-SR-7.2.12.2-1, 2014-SR-7.3.13.2-1]
*> flag: {kind: syntax, at: [2002, 2014]}
*> control: flag-native-arithmetic-inside-an-alphabet-clause-control
*> source-format: free
*>---
*> §2002:7.2.12.2 SR1 (§2014:7.3.13.2 SR1): the directive "may be
*> specified only between clauses in divisions other than the procedure
*> division". It stands inside the ALPHABET clause of the environment
*> division, between the word IS and STANDARD-1.
*> Fails if a directive inside a clause is looked for in data description
*> entries alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. FNAALPH.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A1 IS
>>FLAG-NATIVE-ARITHMETIC OFF *> <<
    STANDARD-1
    CLASS VOWELS IS "A" "E".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X VALUE "E".
PROCEDURE DIVISION.
MAIN-PARA.
    IF W IS VOWELS DISPLAY "VOWEL" END-IF
    STOP RUN.
