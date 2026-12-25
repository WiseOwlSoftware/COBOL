*>--- conformance-case
*> id: flag_85_corresponding_subtract
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_corresponding_subtract_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 b: "In an ADD, MOVE, or SUBTRACT statement with
*> the CORRESPONDING phrase, if subscripting with other than a constant
*> is specified on any of the operands, the statement shall be flagged."
*> I is a data item, the subscript of the sending operand.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85CS.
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
>>FLAG-85 CORRESPONDING
    SUBTRACT CORRESPONDING GE (I) FROM G2 *> <<
    MOVE F1 OF G2 TO F-E
    DISPLAY "SUBTRACT " F-E
    STOP RUN.
