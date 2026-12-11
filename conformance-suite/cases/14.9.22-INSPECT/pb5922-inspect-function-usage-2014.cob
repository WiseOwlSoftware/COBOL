*>--- conformance-case
*> id: pb5922-inspect-function-usage-2014
*> rules: [SR-14.9.22.3-1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB5922 - a diagnostic at --std 2014 cites the rule of 2014. INSPECT refuses an integer function-identifier because the
*> function-type rule gives an integer function no usage: §2014:15.2 item 5: "An integer function has an operational sign and no digits to the right of the decimal point."
*>   cite.py: OK  §2014:15.2 item 5
*> The COBOL1626 message names the function-type rule of 2014 (and the numeric-function and index-function items beside it),
*> never the 2023 number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922I14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 R PIC X(4).
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           INSPECT FUNCTION INTEGER(N) TALLYING K FOR ALL "A"
           STOP RUN.
