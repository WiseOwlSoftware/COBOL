*>--- conformance-case
*> id: flag_85_corresponding_index_name_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_corresponding_index_name: the same program with
*> the literal 2 as the subscript, a constant, so nothing is flagged.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85IXC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 GE OCCURS 2 INDEXED BY IX.
      10 F1 PIC 99.
01 G2.
   05 F1 PIC 99.
01 F-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 3 TO F1 OF GE (1)
    MOVE 8 TO F1 OF GE (2)
    MOVE 20 TO F1 OF G2
    SET IX TO 2
>>FLAG-85 CORRESPONDING ON
    MOVE CORRESPONDING GE (2) TO G2 *> <<
    MOVE F1 OF G2 TO F-E
    DISPLAY "MOVE " F-E
    STOP RUN.
