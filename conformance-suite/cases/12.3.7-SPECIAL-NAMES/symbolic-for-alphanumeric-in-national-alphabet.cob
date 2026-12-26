*>--- conformance-case
*> id: symbolic-for-alphanumeric-in-national-alphabet
*> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16, 2002-SR-12.2.6.2-16]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: suite14_symbolic_characters_in_alphabets
*> source-format: free
*>---
*> §2023:12.3.7.3 SR16 e 1 (§2014:12.3.6.2 SR16, §2002:12.2.6.2 SR16): "alphabet-name-3 shall reference an alphabet that defines an
*> alphanumeric character set".
*> The ALPHANUMERIC phrase is specified and the alphabet defines a national set. A compiler that checks the class of the alphabet only
*> for the NATIONAL phrase and for a clause without a phrase accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ESYA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET NL FOR NATIONAL IS N"P" N"Q"
    SYMBOLIC CHARACTERS FOR ALPHANUMERIC S1 IS 1 IN NL. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
