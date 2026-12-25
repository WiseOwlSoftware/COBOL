*>--- conformance-case
*> id: literal_between_two_spaces_control
*> rules: [SR-8.3.5-5, 2014-SR-8.3.2-5, 2002-SR-8.3.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.3.5 SR5, §2014:8.3.2 SR5 and §2002:8.3.2 SR5: a literal between two
*> separators. The control of literal-against-the-word-before-it and
*> literal-against-the-word-after-it.
IDENTIFICATION DIVISION.
PROGRAM-ID. LITSEP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AB" TO A
    DISPLAY A
    STOP RUN.
