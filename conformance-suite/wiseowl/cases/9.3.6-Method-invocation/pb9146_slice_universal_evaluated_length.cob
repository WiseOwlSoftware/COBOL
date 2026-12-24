*>--- conformance-case
*> id: pb9146_slice_universal_evaluated_length
*> rules: [GR-9.3.6-L3.3, GR-9.3.6-L2.6, GR-14.9.23.4-7, 2014-GR-14.9.22.3-7]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> WiseOwl COBOL's reading (docs/conformance, D-RM1): the PICTURE clause of a slice is as many repetitions of the symbol of its
*> category as it has positions, so a slice conforms to an elementary formal parameter of its class, category, usage and length.
*> A universal reference gives the method no description at compile time, so the evaluated length decides when the program runs.
*> DERIVATION (X = "abcdefg"):
*>   N = 2  X (6:N) is "fg", of the formal parameter's length      -> the method runs and X ends in "PQ"
*>   N = 3  X (1:N) has 3 positions and the formal parameter 2     -> EC-OO-METHOD, X unchanged
*>   N = 9  X (3:N) ends outside X (8.4.3.3.4 GR3)                 -> EC-BOUND-REF-MOD, before a method is looked for
*>   X (3:2) opposite an ANY LENGTH formal parameter               -> EC-OO-UNIVERSAL (14.9.23.4 GR7 c))
*>   N = 3  a result of 3 positions into X (2:N)                   -> "ABC" in positions 2 to 4
*>   N = 4  the same into 4 positions                              -> EC-OO-UNIVERSAL, X unchanged
>>TURN EC-OO EC-BOUND CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. H9146U INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. M2.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
PROCEDURE DIVISION USING BY REFERENCE A.
    DISPLAY "M2:" A "|"
    MOVE "PQ" TO A.
END METHOD M2.
IDENTIFICATION DIVISION.
METHOD-ID. MA.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X ANY LENGTH.
PROCEDURE DIVISION USING BY REFERENCE A.
    DISPLAY "MA:" A "|".
END METHOD MA.
IDENTIFICATION DIVISION.
METHOD-ID. RX.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(3).
PROCEDURE DIVISION RETURNING R.
    MOVE "ABC" TO R.
END METHOD RX.
END FACTORY.
END CLASS H9146U.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146UH.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS H9146U.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
01 U USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
H-P.
    DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    SET U TO H9146U
    INVOKE U "M2" USING X (6:N)
    DISPLAY X
    MOVE 3 TO N
    INVOKE U "M2" USING X (1:N)
    DISPLAY X
    MOVE 9 TO N
    INVOKE U "M2" USING X (3:N)
    INVOKE U "MA" USING X (3:2)
    MOVE 3 TO N
    INVOKE U "RX" RETURNING X (2:N)
    DISPLAY X
    MOVE 4 TO N
    INVOKE U "RX" RETURNING X (2:N)
    DISPLAY X
    STOP RUN.
END PROGRAM N9146UH.
