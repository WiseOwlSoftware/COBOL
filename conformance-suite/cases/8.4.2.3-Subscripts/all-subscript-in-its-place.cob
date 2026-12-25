*>--- conformance-case
*> id: all-subscript-in-its-place
*> rules: [SR-8.4.2.3.3-6, 2014-SR-8.4.1.2.2-6, 2002-SR-8.4.1.2.2-6, 2014-FMT-8.4.1.2.1,
*>    2002-FMT-8.4.1.2.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1030-all-subscript-outside-function: the receiving operand has the subscript 3, and ALL is the subscript
*> of a function's argument.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8AL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
SPECIAL-NAMES.
    ALPHABET ISO-SEQ IS STANDARD-1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TB.
   05 E PIC X OCCURS 5.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "BEDCA" TO TB.
    MOVE "Z" TO E (3).
    DISPLAY TB " " FUNCTION MAX (E (ALL)).
    STOP RUN.
