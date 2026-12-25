*>--- conformance-case
*> id: free_debugging_line_holds_a_replace_statement
*> rules: [2002-GR-6.3.4-p3]
*> accept: [2002]
*> files: [FDBGCPY.cpy]
*> source-format: free
*>---
*> §2002:6.3.4: "After all COPY and REPLACE statements have been
*> processed, a debugging line has the characteristics of a comment line
*> if the WITH DEBUGGING MODE clause is not specified in the
*> SOURCE-COMPUTER paragraph." The first debugging line holds a REPLACE
*> statement, which is processed: DISPLAY AAA has become DISPLAY BBB.
*> The second is a comment line and displays nothing. The third holds the
*> one text-word of pseudo-text-1 of a COPY statement, so the library text
*> DISPLAY CCC has become DISPLAY BBB.
*> Fails if AAA is displayed after it, that is, when the line is a
*> comment line before the REPLACE statement is processed, and if CPY is
*> displayed or the COPY statement refused, that is, when it is one before
*> the COPY statement is processed.
IDENTIFICATION DIVISION.
PROGRAM-ID. FDBGRPL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AAA PIC X(3) VALUE "OLD".
01 BBB PIC X(3) VALUE "NEW".
01 CCC PIC X(3) VALUE "CPY".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY AAA.
>>D REPLACE ==AAA== BY ==BBB==.
    DISPLAY AAA.
>>D DISPLAY "DEBUG".
    REPLACE OFF.
    DISPLAY AAA.
    COPY FDBGCPY REPLACING ==
>>D CCC
    == BY ==BBB==.
    STOP RUN.
