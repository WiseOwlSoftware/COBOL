*>--- conformance-case
*> id: pb1359_floating_continuation_free
*> rules: [GR-6.1-1, SR-6.2.3.2-4, GR-6.5-4, GR-6.5-8, SR-7.2.4.3-8,
*>    SR-6.2.3.1-p1, SR-6.4.1-p1, SR-6.4.2-p4, SR-6.4.3-p1, GR-6.4.1-p2,
*>    GR-6.2.3.1-T1.3, SR-6.4.2-p2, 2014-GR-6.2.2-T1.3,
*>    2014-GR-6.3.4-p5, 2014-GR-6.5-p1, 2014-GR-8.1.2-T2.3,
*>    2014-SR-6.1-3, 2014-GR-6.5-4, 2014-GR-6.5-8, 2014-SR-7.2.3.2-8,
*>    2014-SR-6.2.2.1-4, 2014-SR-6.3.4-2, 2014-SR-6.4-p2,
*>    2014-SR-6.4.1-p4, 2014-SR-6.4.3-p1, 2014-SR-6.2.2-p1,
*>    2014-SR-6.4.1-p1, 2014-SR-6.4.1-p2, 2014-SR-6.4.3.1-p1,
*>    2014-FMT-7.3.19.1, 2002-SR-6.3.1-p2, SR-6.1-3, 2002-GR-6.1.2-T1.3,
*>    2002-SR-6.1.2-p1, 2002-GR-6.4-9, 2002-GR-6.4-4, 2002-GR-6.4-p1, GR-6.5-p1,
*>    2002-GR-8.1.2-T2.3, 2002-SR-6-3, 2002-SR-6.1.2.1-4,
*>    2002-SR-6.2.4-2, 2002-SR-6.3.2-p1, 2014-SR-6.4.2-p1,
*>    2002-SR-6.3.3-p1, SR-6.4.4.1-p1, 2002-SR-6.3.3.1-p1,
*>    SR-6.4.4.2-p1, 2014-SR-6.4-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
>>SOURCE FORMAT FREE
*> kb/Work PB1359 - the FLOATING literal continuation indicator, free form (6.4.2: 'When such a
*> literal is incomplete at the end of a line, the incomplete portion of the literal shall be
*> terminated by a floating continuation indicator' - the ONLY way to continue a literal in free
*> form). 6.5 4) and 8) as in the fixed-form golden. A comment line and a blank line between the
*> parts; the first nonblank character of each continuation line is the opening quotation symbol.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1359FR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-A PIC X(20) VALUE "ABC"-
   "DEF".
01 W-B PIC X(12) VALUE 'IT''S'-
*> a comment line between the parts

   ' OK'.
01 W-N PIC N(6) VALUE N"AB"-
   "CD".
01 W-X PIC X(3) VALUE X"4142"-
   "43".
01 W-S PIC X(12) VALUE "AB  "-   
   "CD".
01 W-T PIC X(11) VALUE "ONE"-
   "TWO"-
   "THREE".
PROCEDURE DIVISION.
    DISPLAY "[" W-A "]".
    DISPLAY "[" W-B "]".
    IF W-N = N"ABCD" DISPLAY "N-OK".
    DISPLAY "[" W-X "]".
    DISPLAY "[" W-S "]".
    DISPLAY "[" W-T "]".
    REPLACE ==XX1== BY ==MOVE "HELLO-WO"-
        "RLD" TO W-A==.
    XX1.
    DISPLAY "[" W-A "]".
    STOP RUN.
