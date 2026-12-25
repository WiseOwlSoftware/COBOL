*>--- conformance-case
*> id: exception-file-n-of-a-sort-file
*> rules: [SR-8.4.3.2.3-8, AR-15.29.3-1]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: exception_file_argument_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the number,
*> class, category, and type of argument-1 are given for intrinsic functions
*> in the definition of that intrinsic function".
*> §2023:15.29.3 AR1 is such a rule, for the type of the argument: it "shall
*> be the name of a file connector that is specified in an FD statement." S1
*> has an SD entry.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXFARG23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "exfarg1.dat".
    SELECT S1 ASSIGN TO "exfarg2.dat".
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-REC PIC X(5).
SD S1.
01 S1-REC PIC X(5).
WORKING-STORAGE SECTION.
01 W PIC X(5).
01 N PIC N(5).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "[" FUNCTION EXCEPTION-FILE(F1) "]"
    MOVE ALL N"*" TO N
    STRING FUNCTION EXCEPTION-FILE-N(S1) DELIMITED BY SIZE INTO N *> <<
    IF N = N"  ***" DISPLAY "NATIONAL SPACES" ELSE DISPLAY "WRONG" END-IF
    STOP RUN.
