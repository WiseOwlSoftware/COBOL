*>--- conformance-case
*> id: pb8041_string_into_creates_element
*> rules: [SR-14.9.43.3-10, GR-8.5.1.9.3-p1, 2014-GR-8.5.1.6.3.2-p1]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB8041. The INTO identifier of a STRING statement is a receiving operand (2023:14.9.43.3 SR10; 2014:14.9.39.2
      *> SR10), so an element past the current capacity is created (8.5.1.9.3; 2014:8.5.1.6.3.2). STRING changes only the
      *> positions it transfers to (2023:14.9.43.4 GR7), so the others hold what INITIALIZED gave the new element.
      *>  1  the whole element is filled.    2  two of three positions: the third keeps the VALUE's "c".
      *>  3  a group element: GB keeps its second digit.    4  an element that exists is not created again.
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8041SI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   02 E PIC X(3) OCCURS DYNAMIC CAPACITY IN C INITIALIZED VALUE "abc".
01 G.
   02 GE OCCURS DYNAMIC CAPACITY IN GC INITIALIZED.
      03 GA PIC X VALUE "p".
      03 GB PIC 9(2) VALUE 12.
01 L PIC 99.
PROCEDURE DIVISION.
    STRING "xyz" DELIMITED BY SIZE INTO E (3)
    MOVE C TO L
    DISPLAY "1 " L " " E (1) E (2) E (3)
    SET C TO 0
    STRING "xy" DELIMITED BY SIZE INTO E (2)
    MOVE C TO L
    DISPLAY "2 " L " " E (1) E (2)
    STRING "zz" DELIMITED BY SIZE INTO GE (3)
    MOVE GC TO L
    DISPLAY "3 " L " " GE (3)
    STRING "Q" DELIMITED BY SIZE INTO E (1)
    MOVE C TO L
    DISPLAY "4 " L " " E (1) E (2)
    STOP RUN.
