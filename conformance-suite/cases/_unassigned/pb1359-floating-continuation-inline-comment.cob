*>--- conformance-case
*> id: pb1359-floating-continuation-inline-comment
*> rules: [SR-6.3.7.3-p1, SR-6.4.4.3-p1, 2014-SR-6.2.2.1-2,
*>    2014-SR-6.4.3.2-p1]
*> source-format: free
*> portable: unverified
*>---
*> 6.4.4.3: 'An inline comment may be written on any line of a compilation
*> group except on a line that contains a floating literal continuation
*> indicator.' (kb/Work PB1359, free form)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1359CMT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(12) VALUE "AB"- *> not here
   "CD".
PROCEDURE DIVISION.
DISPLAY X.
    STOP RUN.
