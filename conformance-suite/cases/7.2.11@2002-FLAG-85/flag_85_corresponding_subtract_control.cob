*>--- conformance-case
*> id: flag_85_corresponding_subtract_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_corresponding_subtract: the same program under
*> ALL with CORRESPONDING OFF, so the other options are on and do not
*> flag the statement either.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85CSC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9 VALUE 2.
01 G1.
   05 GE OCCURS 2.
      10 F1 PIC 99.
01 G2.
   05 F1 PIC 99.
01 F-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 3 TO F1 OF GE (1)
    MOVE 8 TO F1 OF GE (2)
    MOVE 20 TO F1 OF G2
    MOVE 2 TO I
>>FLAG-85 ALL ON
>>FLAG-85 CORRESPONDING OFF
    SUBTRACT CORRESPONDING GE (I) FROM G2 *> <<
    MOVE F1 OF G2 TO F-E
    DISPLAY "SUBTRACT " F-E
    STOP RUN.
