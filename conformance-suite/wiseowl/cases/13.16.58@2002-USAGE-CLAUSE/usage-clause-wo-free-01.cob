*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5922-object-reference-unknown-class
*> rules: [2002-GR-13.16.58.3-14]
*> portable: unverified
*>---
*> kb/Work PB5922. A USAGE OBJECT REFERENCE item names a class or interface the compilation group does not define
*> (§2002:13.16.58.3 GR14): the program is refused at COBOL-2002 with COBOL0813, citing the 2002 rule.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5922OC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 OBJ USAGE OBJECT REFERENCE NOSUCH.
PROCEDURE DIVISION.
    STOP RUN.
