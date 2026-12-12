*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1359_floating_continuation_free
*> rules: [GR-6.1-1, SR-6.2.3.2-4, GR-6.5-4, GR-6.5-8, SR-7.2.4.3-8]
*> accept: [2002]
*> portable: unverified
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
    GOBACK.
END PROGRAM PB1359FR.
*>--- test
*> id: pb1496-free-form-line-256
*> rules: [SR-6.1-3, DOC-A.1-157]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 6.1 3) a): a free-form line has at most 255 character positions.
*> The DISPLAY line below has 256 (kb/Work PB1496: accepted silently).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1496-NEG-256.
PROCEDURE DIVISION.
DISPLAY "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx".
STOP RUN.
*>--- test
*> id: pb1496_free_form_line_255
*> rules: [SR-6.1-3, DOC-A.1-157]
*> accept: [2023]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 6.1 3) a): "The number of character positions on a line may vary from
*> line to line, ranging from a minimum of 0 to a maximum of 255." The DISPLAY line below has
*> EXACTLY 255 positions - accepted; negative/pb1496_free_form_line_256 has 256.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1496OK.
PROCEDURE DIVISION.
DISPLAY "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx".
GOBACK.
END PROGRAM PB1496OK.
