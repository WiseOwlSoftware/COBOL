*>--- conformance-case
*> id: validate_checks_n_and_e_positions
*> rules: [2014-GR-13.18.40.3-14, GR-13.18.40.4-15]
*> accept: {from: 2014}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2014:13.18.40.3 GR14: VALIDATE checks each position by its symbol. The
*> position of E holds "the character 'E'"; a position of N holds a character
*> of the national character set. The B between the N symbols holds a space,
*> which shows that the national edited item is checked position by position.
*> A compiler that checks no edited item shows V in all four lines; one that
*> takes a national edited item to be alphanumeric, or the E to be a digit
*> position, shows E in line 1 or 3.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALNEPOS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R6.
   05 E6 PIC +9.9E+99.
01 R6X REDEFINES R6 PIC X(8).
01 R12.
   05 E12 PIC NNBNN.
01 R12X REDEFINES R12 PIC N(5).
01 M6 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR E6
            VALIDATE-STATUS "V" WHEN NO ERROR FOR E6.
01 M12 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR E12
             VALIDATE-STATUS "V" WHEN NO ERROR FOR E12.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "+1.5E+02" TO R6X
    VALIDATE R6
    DISPLAY "E POSITION HOLDS E: " M6
    MOVE "+1.5X+02" TO R6X
    VALIDATE R6
    DISPLAY "E POSITION HOLDS X: " M6
    MOVE N"AB CD" TO R12X
    VALIDATE R12
    DISPLAY "N POSITIONS, SPACE: " M12
    MOVE N"AB/CD" TO R12X
    VALIDATE R12
    DISPLAY "N POSITIONS, SLANT: " M12
    STOP RUN.
