*>--- conformance-case
*> id: comma_as_a_separator
*> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of fullwidth-comma-as-a-separator: the comma of the repertoire followed by a space is the separator comma.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24SEPC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "A", "B"
    STOP RUN.
