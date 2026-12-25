*>--- conformance-case
*> id: suite23_named_intrinsic_scope
*> rules: [SR-12.3.8.3-12, GR-12.3.8.4-13, 2002-SR-12.2.7.2-12,
*>    2014-SR-12.3.7.2-12, 2002-GR-12.2.7.3-13,
*>    2014-GR-12.3.7.3-13]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.8.3 SR12: "Intrinsic-function-name-1 shall not be specified as a user-defined word within the scope of this REPOSITORY
*> paragraph." §2023:12.3.8.4 GR13: "Within the scope of the containing environment division, intrinsic-function-name-1 may
*> be specified as a function-identifier without being preceded by the keyword FUNCTION, unless specific rules require the use
*> of the keyword FUNCTION."
*> S23NIFA names MAX and UPPER-CASE. There both are functions without the word FUNCTION, as an operand, as an argument of each
*> other's kind and in a condition, and with the word too; the scope reaches the contained program S23NIFB. MIN is not named, so it is
*> a data-name there. The separate program S23NIFC is outside the scope, and MAX is a data-name in it. The refused side is shown
*> by the flag tests pb1083-contained-program-intrinsic-name and pb1083-special-names-intrinsic-words.
*> Fails if a named function needs the word FUNCTION in the scope, if the names that the paragraph does not have are taken
*> from the program, or if the scope reaches a separate program.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23NIFA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION MAX UPPER-CASE INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 MIN PIC 9 VALUE 4.
01 E PIC 99B.
01 T PIC X(3) VALUE "abc".
01 R PIC X(3) VALUE SPACES.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = MAX (3, MIN, MAX (1, 2)) * 5
    DISPLAY "OPERAND " E
    MOVE UPPER-CASE (T) TO R
    DISPLAY "SENDING " R
    IF MAX (3, 8) = FUNCTION MAX (8, 3) AND UPPER-CASE (T) = "ABC"
        DISPLAY "CONDITION"
    ELSE
        DISPLAY "ANOTHER VALUE"
    END-IF
    CALL "S23NIFB"
    CALL "S23NIFC"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23NIFB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 99B.
PROCEDURE DIVISION.
SUB-P.
    COMPUTE E = MAX (11, 12)
    DISPLAY "CONTAINED " E
    GOBACK.
END PROGRAM S23NIFB.
END PROGRAM S23NIFA.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23NIFC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 MAX PIC 9 VALUE 6.
01 E PIC 99B.
PROCEDURE DIVISION.
SUB-P.
    COMPUTE E = MAX + FUNCTION MAX (1, 2)
    DISPLAY "OUTSIDE " E
    GOBACK.
END PROGRAM S23NIFC.
