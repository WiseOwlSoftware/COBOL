*>--- conformance-case
*> id: pb8210-clause-object-property
*> rules: [FMT-8.4.3.9.2, 2002-FMT-8.4.2.9.1, 2014-FMT-8.4.2.9.1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8210. The RECORD KEY clause prints data-name-1 (§2002:12.3.4.11.1, §2014:12.4.4.11.1, §2023:12.4.5.12.2), a
*> user-defined word with its qualifiers (§2002:5.1.3, §2014:5.2.3, §2023:5.2.4). An object property is a format of the identifier
*> (§2002:8.4.2.1.1, §2014:8.4.2.1.1, §2023:8.4.3.1.2), so K OF SELF is no operand of the clause. REFUSED; the control is the same
*> clause with K OF REC, pb8210_clause_qualified_key. Fails if OF SELF is read and dropped.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210RI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210ri.dat" ORGANIZATION IS INDEXED
        RECORD KEY IS K OF SELF.
DATA DIVISION.
FILE SECTION.
FD F.
01 REC.
    05 K PIC XX.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK".
    STOP RUN.
