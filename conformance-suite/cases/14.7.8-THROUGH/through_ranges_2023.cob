*>--- conformance-case
*> id: through_ranges_2023
*> rules: [GR-14.7.8-p1, GR-14.7.8-p2, GR-14.7.8-1, GR-14.9.13.4-2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.7.8: "This specification applies to THROUGH phrases specified in the VALUE clause and the EVALUATE statement." "A
*> THROUGH phrase specifies a range of values, literal-1 through literal-2." 1): "When the range of values is defined by
*> numeric literals, the range of values includes literal-1, literal-2, and all algebraic values between literal-1 and
*> literal-2." §2023:14.9.13.4 GR2: "The manner of determining the range of values specified by the THROUGH phrase is described
*> in 14.7.8, THROUGH phrase."
*> V is the condition-name IN-RANGE of a VALUE clause, E the WHEN phrase of an EVALUATE statement; both ranges run from -1.5
*> through 2.5. The values are the two literals, three between them (0, 1.25 and -1.49) and the nearest value to each literal
*> outside the range.
*> Fails if an end of the range is left out, if a value between the ends that is no integer is, or if a value outside is in.
IDENTIFICATION DIVISION.
PROGRAM-ID. THRURANGES23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S9V99.
   88 IN-RANGE VALUE -1.5 THROUGH 2.5.
01 N-E PIC -9.99.
PROCEDURE DIVISION.
MAIN-P.
    MOVE -1.51 TO N PERFORM SHOW-N
    MOVE -1.5 TO N PERFORM SHOW-N
    MOVE -1.49 TO N PERFORM SHOW-N
    MOVE 0 TO N PERFORM SHOW-N
    MOVE 1.25 TO N PERFORM SHOW-N
    MOVE 2.5 TO N PERFORM SHOW-N
    MOVE 2.51 TO N PERFORM SHOW-N
    STOP RUN.
SHOW-N.
    MOVE N TO N-E
    IF IN-RANGE DISPLAY "V" N-E " IN" ELSE DISPLAY "V" N-E " OUT" END-IF
    EVALUATE N
        WHEN -1.5 THRU 2.5 DISPLAY "E" N-E " IN"
        WHEN OTHER DISPLAY "E" N-E " OUT"
    END-EVALUATE.
