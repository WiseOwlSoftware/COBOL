*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4766-concat-numeric-display-item-beside-national
*> rules: [AR-15.18.3-1]
*> portable: unverified
*>---
*> kb/Work PB4766 review R1-3 - A NUMERIC DISPLAY ITEM BESIDE A NATIONAL ARGUMENT.
*> ISO 15.18.3 r2: "if any argument is usage national, all arguments shall be usage national" (cite.py --check
*> 15.18.3 'usage national'). DI is a PIC 99 item of usage display, NN a national item, so CONCAT refuses the
*> mixture (COBOL1627). The numeric-item arm of the usage screen used to continue before the r2 test, and the
*> program compiled and printed 07AB.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4766DIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DI PIC 99 VALUE 7.
01 NN PIC N(3) USAGE NATIONAL VALUE N"AB".
PROCEDURE DIVISION.
    DISPLAY FUNCTION CONCAT(DI NN).
    STOP RUN.
*>--- test
*> id: pb4766-page-counter-concat-argument
*> rules: [AR-15.18.3-1]
*> portable: unverified
*>---
*> kb/Work PB4766 review R1-1 - PAGE-COUNTER IS NOT A CONCAT ARGUMENT.
*> ISO 15.18.3 r3: a numeric argument "shall be usage display or national" and an unsigned integer (cite.py --check
*> 15.18.3 'usage display or national'). PAGE-COUNTER references a "temporary unsigned integer data item"
*> (8.4.3.15.4 GR1) whose implicit description is an unsigned 32-bit binary integer (docs/CONFORMANCE.md section 3, the
*> counter registers' declared description), so CONCAT refuses it exactly as it refuses a declared BINARY item
*> (COBOL1627). The bound screen answered no usage for the register and let the program compile and print 0000000001A.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4766PCC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPTF ASSIGN TO "pb4766pcc.rpt".
DATA DIVISION.
FILE SECTION.
FD RPTF REPORT IS R1.
WORKING-STORAGE SECTION.
01 X20 PIC X(20).
REPORT SECTION.
RD R1 PAGE LIMIT 10 LINES.
01 D1 TYPE DETAIL LINE PLUS 1.
   05 COLUMN 1 PIC X(3) VALUE "DET".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT RPTF.
    INITIATE R1.
    MOVE FUNCTION CONCAT(PAGE-COUNTER OF R1 "A") TO X20.
    TERMINATE R1.
    CLOSE RPTF.
    STOP RUN.
*>--- test
*> id: pb4801-concat-numeric-literal-beside-national
*> rules: [AR-15.18.3-1]
*> portable: unverified
*>---
*> kb/Work PB4801 (PB4766 review R2-1) - A NUMERIC LITERAL BESIDE A NATIONAL ARGUMENT.
*> ISO 15.18.3 r2: "if any argument is usage national, all arguments shall be usage national" (cite.py --check
*> 15.18.3 'usage national'). The literal 7 has implied usage display (9.3.6 SR3), NN a national item, so CONCAT refuses the
*> mixture (COBOL1627). The numeric-literal arm of the usage screen used to continue before the r2 test, and the
*> program compiled and printed 7AB.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4801NLN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NN PIC N(3) USAGE NATIONAL VALUE N"AB".
PROCEDURE DIVISION.
    DISPLAY FUNCTION CONCAT(7 NN).
    STOP RUN.
