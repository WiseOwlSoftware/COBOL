*>--- conformance-case
*> id: program-pointer-with-picture
*> rules: [2014-SR-13.16.2-8, SR-13.16.3-8,
*>    2002-SR-13.14.2-8]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: program-pointer-with-picture-ok
*> source-format: free
*>---
*> ISO 1989:2023 13.16.3 SR8 - the PICTURE clause shall not be specified for an item whose usage is
*> program-pointer (COBOL0881).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPP03.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP PIC X(8) USAGE PROGRAM-POINTER.  *> <<
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
