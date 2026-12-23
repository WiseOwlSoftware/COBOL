*>--- conformance-case
*> id: pb8041_size_error_creates_nothing
*> rules: [GR-8.5.1.9.3-p1, 2014-GR-8.5.1.6.3.2-p1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB8041; determination D-DYNREF. A resultant whose size error keeps its value "unchanged" (14.7.5; 2014:14.7.4)
      *> had no element at the start of the statement, and none is created: no value was stored into it.
      *>  1  no size error: created.    2  the value does not fit.    3  a zero divisor.
      *>  4  beside a resultant that is too small, the two that take the value are created.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8041SE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U.
   02 N PIC 9(3) OCCURS DYNAMIC CAPACITY IN UC.
01 L PIC 99.
01 Z PIC 9 VALUE 0.
PROCEDURE DIVISION.
    COMPUTE N (3) = 5 ON SIZE ERROR DISPLAY "SE" END-COMPUTE
    MOVE UC TO L
    DISPLAY "1 " L " " N (3)
    SET UC TO 0
    COMPUTE N (3) = 5000 ON SIZE ERROR DISPLAY "SE" END-COMPUTE
    MOVE UC TO L
    DISPLAY "2 " L
    DIVIDE 5 BY Z GIVING N (3) ON SIZE ERROR DISPLAY "SE" END-DIVIDE
    MOVE UC TO L
    DISPLAY "3 " L
    COMPUTE L N (2) = 50 ON SIZE ERROR DISPLAY "SE" END-COMPUTE
    COMPUTE N (1) Z N (4) = 50 ON SIZE ERROR DISPLAY "SE" END-COMPUTE
    MOVE UC TO L
    DISPLAY "4 " L " " N (2)
    STOP RUN.
