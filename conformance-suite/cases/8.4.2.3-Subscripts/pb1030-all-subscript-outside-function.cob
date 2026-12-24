*>--- conformance-case
*> id: pb1030-all-subscript-outside-function
*> rules: [SR-8.4.2.3.3-6, 2014-SR-8.4.1.2.2-6, 2002-SR-8.4.1.2.2-6, 2014-FMT-8.4.1.2.1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: all-subscript-in-its-place
*> source-format: free
*>---
*> §2023:8.4.2.3.3 SR6, §2014:8.4.1.2.2 SR6: "The subscript ALL may be used only" for an intrinsic function argument or as
*> the rightmost or only subscript of the table of a SORT statement; §2002:8.4.1.2.2 SR6 says the same.
*> The marked MOVE statement has ALL as the subscript of its receiving operand.
*> Fails if a compiler accepts it, as one that moves the literal to every element does.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1030B.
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
    MOVE "Z" TO E (ALL). *> <<
    DISPLAY TB " " FUNCTION MAX (E (ALL)).
    STOP RUN.
