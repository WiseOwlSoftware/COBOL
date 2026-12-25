*>--- conformance-case
*> id: move_to_and_from_a_bit_group
*> rules: [2002-GR-14.8.24.3-2, 2014-GR-14.9.24.3-4, GR-14.9.25.4-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.25.4 GR4 (§2014:14.9.24.3 GR4, §2002:14.8.24.3 GR2): "Bit group items and national group items are
*> treated as elementary items in the MOVE statement."
*> G is a bit group of four boolean positions, B an elementary item of six. The MOVE statements are elementary
*> moves of the class boolean: they align at the left and fill with boolean zeros.
*> A compiler that treats the bit group as an alphanumeric group fills with spaces.
IDENTIFICATION DIVISION.
PROGRAM-ID. MTFBG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G GROUP-USAGE BIT.
   05 G1 PIC 1 VALUE B"0".
   05 G2 PIC 1(3) VALUE B"111".
01 B PIC 1(6) VALUE B"111111".
01 X PIC X(6).
01 X1 PIC X.
01 X3 PIC X(3).
PROCEDURE DIVISION.
M-P.
    MOVE G TO B
    MOVE B TO X
    DISPLAY "FROM THE GROUP " X
    MOVE B"1" TO G
    MOVE G1 TO X1
    MOVE G2 TO X3
    DISPLAY "TO THE GROUP " X1 " " X3
    STOP RUN.
