*>--- conformance-case
*> id: pb1359-floating-continuation-no-content
*> rules: [SR-6.4.2-p2, 2014-SR-6.4.1-p2]
*> source-format: free
*> portable: unverified
*>---
*> 6.4.2: 'At least one alphanumeric character, national character, or
*> hexadecimal digit of the literal content shall be specified on the
*> continued line and on each continuation line.' The continuation line
*> below holds none (kb/Work PB1359, free form).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1359EMP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(12) VALUE "AB"-
   "".
PROCEDURE DIVISION.
DISPLAY X.
    STOP RUN.
