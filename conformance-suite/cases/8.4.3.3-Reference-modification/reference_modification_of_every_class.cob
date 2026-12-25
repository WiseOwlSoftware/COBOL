*>--- conformance-case
*> id: reference_modification_of_every_class
*> rules: [SR-8.4.3.3.3-1, GR-8.4.3.3.4-1, GR-8.4.3.3.4-5, 2014-GR-8.4.2.3.3-5, 2014-SR-8.4.2.3.2-1, 2002-SR-8.4.2.3.2-1,
*>    SR-8.4.3.3.3-5, 2014-SR-8.4.2.3.2-5, 2002-SR-8.4.2.3.2-5,
*>    2002-GR-8.4.2.3.3-1, 2014-GR-8.4.2.3.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.4.3.3.3 SR1 lists the data items that may be reference modified: boolean, national, alphanumeric elementary and group,
*> alphabetic, numeric-edited, alphanumeric-edited, national-edited, numeric of usage display or national, and a group. §2023:
*> 8.4.3.3.4 GR1: the leftmost position is a boolean, alphanumeric or national position as the item is boolean, alphanumeric or
*> national; GR2 and GR3 make the other usage display items alphanumeric and the other usage national items national.
*> One line for each, with the positions that the modifier names, counted from 1. A boolean result is compared with the literal
*> of its positions, a national one likewise.
*>  BITS 01101001 (2:3) is 110, for usage display, usage bit and a bit group; VWXYZ (2:3) is WXY; ABCDE (4:) is DE; the group
*>  ABCDE12345 (4:4) is DE12; $1,234.50 (2:5) is 1,234; AB/CD (3:2) is /C; 12345 (2:3) is 234; -123 with a separate leading
*>  sign (1:2) is -1, the sign being position 1 (GR4).
*> The last line: a reference-modified boolean item receives. MOVE B"00" to positions 2 and 3 of 01101001 gives 00001001,
*> for usage bit and usage display.
*> Fails if one of these items is refused, or if the position is counted in bytes where it is a national or a boolean position.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8RMC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BD PIC 1(8) USAGE DISPLAY VALUE B"01101001".
01 BB PIC 1(8) USAGE BIT VALUE B"01101001".
01 BG GROUP-USAGE BIT.
   05 BG1 PIC 1(3) VALUE B"011".
   05 BG2 PIC 1(5) VALUE B"01001".
01 NA PIC N(5) VALUE N"VWXYZ".
01 NG GROUP-USAGE NATIONAL.
   05 NG1 PIC N(2) VALUE N"VW".
   05 NG2 PIC N(3) VALUE N"XYZ".
01 AN PIC X(5) VALUE "ABCDE".
01 AG.
   05 AG1 PIC X(5) VALUE "ABCDE".
   05 AG2 PIC 9(5) VALUE 12345.
01 AL PIC A(5) VALUE "ABCDE".
01 NE PIC $9,999.99.
01 AE PIC XX/XX.
01 NNE PIC NN/NN.
01 ND PIC 9(5) VALUE 12345.
01 NN PIC 9(5) USAGE NATIONAL VALUE 12345.
01 NS PIC S9(3) SIGN IS LEADING SEPARATE VALUE -123.
PROCEDURE DIVISION.
MAIN-P.
    IF BD(2:3) = B"110" DISPLAY "BOOLEAN DISPLAY" ELSE DISPLAY "BOOLEAN DISPLAY WRONG" END-IF
    IF BB(2:3) = B"110" DISPLAY "BOOLEAN BIT" ELSE DISPLAY "BOOLEAN BIT WRONG" END-IF
    IF BG(2:3) = B"110" DISPLAY "BIT GROUP" ELSE DISPLAY "BIT GROUP WRONG" END-IF
    IF NA(2:3) = N"WXY" DISPLAY "NATIONAL" ELSE DISPLAY "NATIONAL WRONG" END-IF
    IF NG(2:3) = N"WXY" DISPLAY "NATIONAL GROUP" ELSE DISPLAY "NATIONAL GROUP WRONG" END-IF
    DISPLAY "ALPHANUMERIC " AN(4:)
    DISPLAY "GROUP " AG(4:4)
    DISPLAY "ALPHABETIC " AL(2:3)
    MOVE 1234.50 TO NE
    DISPLAY "NUMERIC-EDITED " NE(2:5)
    MOVE "ABCD" TO AE
    DISPLAY "ALPHANUMERIC-EDITED " AE(3:2)
    MOVE N"ABCD" TO NNE
    IF NNE(3:2) = N"/C" DISPLAY "NATIONAL-EDITED" ELSE DISPLAY "NATIONAL-EDITED WRONG" END-IF
    DISPLAY "NUMERIC DISPLAY " ND(2:3)
    IF NN(2:3) = N"234" DISPLAY "NUMERIC NATIONAL" ELSE DISPLAY "NUMERIC NATIONAL WRONG" END-IF
    DISPLAY "SEPARATE SIGN " NS(1:2)
    MOVE B"00" TO BB(2:2)
    MOVE B"00" TO BD(2:2)
    IF BB = B"00001001" AND BD = B"00001001"
        DISPLAY "BOOLEAN RECEIVING"
    ELSE
        DISPLAY "BOOLEAN RECEIVING WRONG"
    END-IF
    STOP RUN.
