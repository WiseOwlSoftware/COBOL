*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1746-line-counter-string-sender
*> rules: [GR-8.4.3.15.4-1, SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB1746 - LINE-COUNTER IS NOT A STRING SENDER EITHER.
*> The twin of pb1746-page-counter-string-sender: both report counters share ONE implicit description
*> (AlgebraicRanges.DescribeCounter), so the register that is not usage display is refused whichever of the
*> two is named (ISO 14.9.43.3 SR1; 8.4.3.15.4 GR1).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1746LST.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPTF ASSIGN TO "pb1746lst.rpt".
DATA DIVISION.
FILE SECTION.
FD RPTF REPORT IS R1.
WORKING-STORAGE SECTION.
01 X30 PIC X(30).
01 X4 PIC X(4).
01 A PIC X(10) VALUE "0000000001".
REPORT SECTION.
RD R1 PAGE LIMIT 10 LINES.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X(3) VALUE "DET".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RPTF.
    INITIATE R1.
    GENERATE D1.
    STRING LINE-COUNTER OF R1 DELIMITED BY SIZE INTO X30.
    TERMINATE R1.
    CLOSE RPTF.
    STOP RUN.
*>--- test
*> id: pb1746-page-counter-string-sender
*> rules: [GR-8.4.3.15.4-1, SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB1746 - PAGE-COUNTER IS NOT A STRING SENDER.
*> STRING's identifiers "shall be described implicitly or explicitly as usage display or national"
*> (ISO 14.9.43.3 SR1). PAGE-COUNTER and LINE-COUNTER reference "temporary unsigned integer data items"
*> (8.4.3.15.4 GR1) whose implicit description is an unsigned 32-bit binary integer (GnuCOBOL's USAGE
*> UNSIGNED-INT; docs/CONFORMANCE.md section 3, the counter registers' declared description), which is
*> not usage display, so SR1 refuses it exactly as it refuses a declared BINARY item (cobc 3.2.0 refuses
*> the register too). It used to compile, because the registers were PIC 9(18) USAGE DISPLAY.
*> Edition-invariant: SR1 is unchanged at 85/2002/2014/2023.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1746STR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPTF ASSIGN TO "pb1746str.rpt".
DATA DIVISION.
FILE SECTION.
FD RPTF REPORT IS R1.
WORKING-STORAGE SECTION.
01 X30 PIC X(30).
01 X4 PIC X(4).
01 A PIC X(10) VALUE "0000000001".
REPORT SECTION.
RD R1 PAGE LIMIT 10 LINES.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X(3) VALUE "DET".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RPTF.
    INITIATE R1.
    GENERATE D1.
    STRING PAGE-COUNTER OF R1 DELIMITED BY SIZE INTO X30.
    TERMINATE R1.
    CLOSE RPTF.
    STOP RUN.
*>--- test
*> id: pb1746-page-counter-unstring-sender
*> rules: [GR-8.4.3.15.4-1, SR-14.9.48.3-2]
*> portable: unverified
*>---
*> kb/Work PB1746 - A COUNTER REGISTER IS CATEGORY NUMERIC, WHICH UNSTRING DOES NOT SEND.
*> ISO 14.9.48.3 SR2: "Identifier-1, identifier-2, identifier-3, and identifier-5 shall reference data
*> items of category alphanumeric or national." The report counters are "of class and category numeric"
*> (8.4.3.15.4 GR1), so unstringing one is as illegal as unstringing a PIC 9 item. The binder carries a register
*> as a computed operand, which the sender screen had no arm for: the statement compiled and split the
*> register's character image. Edition-invariant: SR2 is unchanged at 85/2002/2014/2023.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1746UST.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPTF ASSIGN TO "pb1746ust.rpt".
DATA DIVISION.
FILE SECTION.
FD RPTF REPORT IS R1.
WORKING-STORAGE SECTION.
01 X30 PIC X(30).
01 X4 PIC X(4).
01 A PIC X(10) VALUE "0000000001".
REPORT SECTION.
RD R1 PAGE LIMIT 10 LINES.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X(3) VALUE "DET".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RPTF.
    INITIATE R1.
    GENERATE D1.
    UNSTRING PAGE-COUNTER OF R1 DELIMITED BY "0" INTO X4.
    TERMINATE R1.
    CLOSE RPTF.
    STOP RUN.
*>--- test
*> id: pb1746-page-counter-alphanumeric-relation
*> rules: [GR-8.4.3.15.4-1, SR-8.4.3.15.3-1, GR-8.8.4.2.1-6]
*> portable: unverified
*>---
*> kb/Work PB1746 - PAGE-COUNTER IS NOT A USAGE DISPLAY INTEGER, SO IT HAS NO COMPARISON WITH AN ALPHANUMERIC OPERAND.
*> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data
*> item of usage display or national." PAGE-COUNTER is an integer data item (8.4.3.15.3 SR1 admits it wherever
*> one may appear) but its implicit description is an unsigned 32-bit binary integer, not usage display, so
*> comparing it with the alphanumeric item A has no defined meaning (COBOL2532) - as for a declared COMP
*> item (conformance:cases/8.8.4.2-Simple-relation-conditions/pb1468-relation-numeric-not-integer). A numeric
*> comparison (PAGE-COUNTER = 1) is legal; LINAGE-COUNTER, whose size is the page size's digits (8.4.3.14.4
*> GR1), IS a usage display item and keeps its alphanumeric comparison.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1746REL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPTF ASSIGN TO "pb1746rel.rpt".
DATA DIVISION.
FILE SECTION.
FD RPTF REPORT IS R1.
WORKING-STORAGE SECTION.
01 X30 PIC X(30).
01 X4 PIC X(4).
01 A PIC X(10) VALUE "0000000001".
REPORT SECTION.
RD R1 PAGE LIMIT 10 LINES.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X(3) VALUE "DET".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RPTF.
    INITIATE R1.
    GENERATE D1.
    IF PAGE-COUNTER OF R1 = A DISPLAY "EQ" END-IF.
    TERMINATE R1.
    CLOSE RPTF.
    STOP RUN.
