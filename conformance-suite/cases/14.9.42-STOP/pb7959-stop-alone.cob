*>--- conformance-case
*> id: pb7959-stop-alone
*> rules: [FMT-14.9.42.2, 2002-FMT-14.8.38.1]
*> source-format: free
*>---
*> The syntax error names the words that the edition prints at the place. 
*> §2023:14.9.42.2, §2014:14.9.42.1 and §2002:14.8.38.1 print RUN after STOP; the
*> literal of the 1985 format is deleted.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7959STOP.
PROCEDURE DIVISION.
MAIN-P.
    STOP.
