*>--- conformance-case
*> id: composite-beside-binary-operand
*> rules: [SR-14.7.7-2, 2002-SR-14.6.6-2, 2014-SR-14.7.6-2]
*> source-format: free
*> portable: unverified
*>---
*> 14.7.7 item 2 b): when any operand is described with usage binary-long (among others) "the
*> composite of all other operands shall not contain more than 31 digits".  L31 and V1 aligned
*> are 31 integer digits + 1 fraction digit = 32.  BL is not counted, and its presence does not
*> lift the limit.  The refusal shall cite 2 b), not 2 a).
IDENTIFICATION DIVISION.
PROGRAM-ID. RC16CB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L31 PIC 9(31) VALUE 1.
01 V1 PIC 9V9 VALUE 1.
01 BL USAGE BINARY-LONG VALUE 1.
01 R PIC 9(31).
PROCEDURE DIVISION.
MAIN-P.
    ADD L31 BL V1 GIVING R.
    STOP RUN.
