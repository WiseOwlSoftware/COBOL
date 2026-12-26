*>--- conformance-case
*> id: flag_85_corresponding_index_name
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_corresponding_index_name_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 b (§2014:7.3.12.3 GR4 b): "In an ADD, MOVE, or
*> SUBTRACT statement with the CORRESPONDING phrase, if subscripting with
*> other than a constant is specified on any of the operands, the
*> statement shall be flagged." The subscript of the sending operand is
*> the index-name IX, which is no constant.
*> The marked line is flagged and the program gives its result all the
*> same: element 2 holds 8. Fails if only a subscript that is a data item
*> counts as other than a constant.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85IX.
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
    MOVE CORRESPONDING GE (IX) TO G2 *> <<
    MOVE F1 OF G2 TO F-E
    DISPLAY "MOVE " F-E
    STOP RUN.
