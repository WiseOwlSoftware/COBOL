*>--- conformance-case
*> id: string_zero_length_operands
*> rules: [GR-14.9.43.4-3, 2014-GR-14.9.39.3-3, 2002-GR-14.8.39.3-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.43.4 GR3 a): "If an identifier-1 references a zero-length item, that sending operand is ignored." c): where the "SIZE
*> phrase is specified or identifier-2 is specified and is a zero-length item, the entire content of literal-1, or the content of
*> the data item referenced by identifier-1, is transferred".
*> Z is a group whose only table has no occurrence. 1: x and y stand side by side and the pointer is 3. 2: Z is the delimiter of
*> ABC, which goes in full, then the hyphen; the pointer is 5.
*> Fails if Z gives a character as a sender, or if as a delimiter it ends the transfer of ABC.
IDENTIFICATION DIVISION.
PROGRAM-ID. STRZERO23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 0.
01 Z.
   05 ZC PIC X OCCURS 0 TO 3 TIMES DEPENDING ON N.
01 A PIC X(3) VALUE "ABC".
01 T PIC X(8) VALUE "........".
01 P PIC 99 VALUE 1.
01 PE PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    STRING "x" DELIMITED BY SIZE Z DELIMITED BY SIZE "y" DELIMITED BY SIZE INTO T WITH POINTER P
        ON OVERFLOW DISPLAY "OVERFLOW" NOT ON OVERFLOW MOVE P TO PE DISPLAY "1 [" T "]" PE
    END-STRING
    MOVE "........" TO T MOVE 1 TO P
    STRING A DELIMITED BY Z "-" DELIMITED BY SIZE INTO T WITH POINTER P
        ON OVERFLOW DISPLAY "OVERFLOW" NOT ON OVERFLOW MOVE P TO PE DISPLAY "2 [" T "]" PE
    END-STRING
    STOP RUN.
