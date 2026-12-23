*>--- conformance-case
*> id: pb7959-arithmetic-is-word-2023
*> rules: [FMT-11.9.5.1]
*> source-format: free
*>---
*> The syntax error names the words that the edition prints at the place. 
*> §2023:11.9.5.1 prints NATIVE, STANDARD-BINARY and STANDARD-DECIMAL.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7959ARITH23.
OPTIONS.
    ARITHMETIC IS FOO.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
