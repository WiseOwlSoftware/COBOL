*>--- conformance-case
*> id: pb5713-condition-name-table-value
*> rules: [FMT-13.16.2, SR-13.16.3-24, 2014-SR-13.18.63.2-10]
*> source-format: free
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.2 Format 3 prints the condition-name entry as
*>     88 condition-name-1 value-clause .
*> "where value-clause is described in 13.18.63, VALUE clause (condition-name format)", and
*> 13.16.3 SR24: "Format 3 or 4 is used for each condition-name." B-TWO's VALUE clause is the table
*> format (literal FROM (subscript) TO (subscript)), which is no condition-name format, so the program
*> shall be refused (COBOL7987). 2014 says it as a syntax rule (13.18.63.2 SR10, "Formats 1 and 2 shall
*> not be specified in a condition-name entry"). Before kb/Work PB5713 the entry bound a condition with
*> no value: IF B-TWO tested false silently and SET B-TWO TO TRUE crashed the compiler.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5713TV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 9 VALUE 2.
   88 B-TWO VALUES 2 FROM (1) TO (1).
PROCEDURE DIVISION.
    IF B-TWO DISPLAY "B IS TWO" END-IF
    SET B-TWO TO TRUE
    DISPLAY "NOT REFUSED"
    STOP RUN.
