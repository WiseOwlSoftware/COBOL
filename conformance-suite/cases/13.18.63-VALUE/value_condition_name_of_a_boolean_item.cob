*>--- conformance-case
*> id: value_condition_name_of_a_boolean_item
*> rules: [SR-13.18.63.3-24]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:13.18.63.3 SR24 applies SR10 and SR17 to a condition-name: "If the
*> category of the subject of the entry is boolean, literals in the VALUE
*> clause shall be boolean literals", and "The words VALUE and VALUES are
*> equivalent."
*> B is a boolean item of three positions. ENDS has two boolean literals
*> after VALUES ARE, MIDDLE two after VALUE IS. A compiler that takes the
*> literals as characters or numbers, or only the first of them, gives
*> another line for one of the four contents.
IDENTIFICATION DIVISION.
PROGRAM-ID. BOOL88.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  B PIC 1(3) VALUE B"100".
    88  ENDS VALUES ARE B"100" B"001".
    88  MIDDLE VALUE IS B"010" B"110".
PROCEDURE DIVISION.
MAIN-P.
    PERFORM SHOW-B
    MOVE B"001" TO B
    PERFORM SHOW-B
    MOVE B"110" TO B
    PERFORM SHOW-B
    MOVE B"011" TO B
    PERFORM SHOW-B
    SET MIDDLE TO TRUE
    IF B = B"010" DISPLAY "SET 010" ELSE DISPLAY "SET WRONG" END-IF
    STOP RUN.
SHOW-B.
    EVALUATE TRUE
        WHEN ENDS DISPLAY "ENDS"
        WHEN MIDDLE DISPLAY "MIDDLE"
        WHEN OTHER DISPLAY "NEITHER"
    END-EVALUATE.
