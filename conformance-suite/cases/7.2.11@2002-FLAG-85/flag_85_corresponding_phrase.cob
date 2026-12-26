*>--- conformance-case
*> id: flag_85_corresponding_phrase
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_corresponding_phrase_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 b: "In an ADD, MOVE, or SUBTRACT statement with
*> the CORRESPONDING phrase, if subscripting with other than a constant
*> is specified on any of the operands, the statement shall be flagged."
*> I is a data item, the subscript of the receiving operand. The control
*> has the option on and the same subscript, in a MOVE statement without
*> the phrase, which is not flagged.
*> Fails if the marked line is not flagged, or if the option looks for
*> the subscript in every ADD, MOVE and SUBTRACT statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85CP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9 VALUE 1.
01 G1.
   05 GE OCCURS 2.
      10 F1 PIC 99.
01 G2.
   05 F1 PIC 99.
01 F-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 3 TO F1 OF GE (1)
    MOVE 3 TO F1 OF GE (2)
    MOVE 8 TO F1 OF G2
    MOVE 2 TO I
>>FLAG-85 CORRESPONDING ON
    MOVE CORR G2 TO GE (I) *> <<
    MOVE F1 OF GE (2) TO F-E
    DISPLAY "MOVE " F-E
    STOP RUN.
