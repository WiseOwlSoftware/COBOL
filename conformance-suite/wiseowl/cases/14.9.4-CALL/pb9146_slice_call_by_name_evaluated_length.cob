*>--- conformance-case
*> id: pb9146_slice_call_by_name_evaluated_length
*> rules: [GR-14.8.2.3.2-L2.2, GR-14.9.4.4-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> WiseOwl COBOL's reading (docs/conformance, D-RM1): the PICTURE clause of a slice is as many repetitions of the symbol of its
*> category as it has positions, so a slice conforms to an elementary formal parameter of its class, category, usage and length.
*> The program is located by its name when the program runs, and it has a program-specifier, so the evaluated length decides.
*> DERIVATION (X = "abcdefg"):
*>   N = 2  X (1:N) is "ab", of the formal parameter's length      -> the program runs and X starts with "PQ"
*>   N = 3  X (1:N) has 3 positions and the formal parameter 2     -> EC-PROGRAM-ARG-MISMATCH, X unchanged
*>   N = 9  X (3:N) ends outside X (8.4.3.3.4 GR3)                 -> EC-BOUND-REF-MOD
>>TURN EC-PROGRAM EC-BOUND CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146NS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
PROCEDURE DIVISION USING BY REFERENCE A.
END PROGRAM N9146NS.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146NM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM N9146NS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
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
    CALL "N9146NS" USING X (1:N)
    DISPLAY X
    MOVE 3 TO N
    CALL "N9146NS" USING X (1:N)
    DISPLAY X
    MOVE 9 TO N
    CALL "N9146NS" USING X (3:N)
    DISPLAY X
    STOP RUN.
END PROGRAM N9146NM.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146NS.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
PROCEDURE DIVISION USING BY REFERENCE A.
    DISPLAY "S:" A "|"
    MOVE "PQ" TO A
    GOBACK.
END PROGRAM N9146NS.
