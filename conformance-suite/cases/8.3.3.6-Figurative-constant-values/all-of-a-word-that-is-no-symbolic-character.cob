*>--- conformance-case
*> id: all-of-a-word-that-is-no-symbolic-character
*> rules: [SR-8.3.3.6.3-4, 2014-SR-8.3.1.2.5.2-4, 2002-SR-8.3.1.2.5.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: all-of-a-symbolic-character
*> source-format: free
*>---
*> §2023:8.3.3.6.3 SR4, §2014:8.3.1.2.5.2 SR4, §2002:8.3.1.2.5.2 SR4: "Symbolic-character-1 shall be specified in the
*> SYMBOLIC CHARACTERS clause of the SPECIAL-NAMES paragraph."
*> The marked statement writes ALL Y, and Y is a data item, not a name of that clause.
*> Fails if a compiler accepts ALL before any name, for example as a repetition of the item's content.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8SF.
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
    MOVE ALL Y TO X. *> <<
    DISPLAY X.
    STOP RUN.
