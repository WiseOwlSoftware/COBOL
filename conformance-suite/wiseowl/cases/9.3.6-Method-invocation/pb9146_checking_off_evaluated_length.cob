*>--- conformance-case
*> id: pb9146_checking_off_evaluated_length
*> rules: [GR-9.3.6-L3.3, GR-9.3.6-L2.6]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> WiseOwl COBOL's reading (docs/conformance, D-RM1): the PICTURE clause of a slice is as many repetitions of the symbol of its
*> category as it has positions, so a slice conforms to an elementary formal parameter of its class, category, usage and length.
*> With --conformance-checking off the compiler does not refuse a slice whose length it does not know (4.2.2), and the method is located by
*> the match rules when the statement runs (9.3.6): the evaluated length decides.
*> DERIVATION (X = "abcdefg", Z = N"vwxyz"):
*>   N = 2  X (3:N) opposite PIC X(2) -> "cd", which becomes "PQ"; Z (2:N) opposite PIC N(2) -> "wx", which becomes "ZQ"
*>   N = 3  neither slice has 2 positions -> EC-OO-METHOD twice, X and Z unchanged
>>TURN EC-OO CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. C9146O INHERITS FROM BASE.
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
METHOD-ID. MN.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC N(2).
PROCEDURE DIVISION USING BY REFERENCE A.
    DISPLAY "MN:" A "|"
    MOVE N"ZQ" TO A.
END METHOD MN.
END FACTORY.
END CLASS C9146O.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146OM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C9146O.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
01 Z PIC N(5) VALUE N"vwxyz".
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
    INVOKE C9146O "M2" USING X (3:N)
    INVOKE C9146O "MN" USING Z (2:N)
    DISPLAY X " " Z
    MOVE 3 TO N
    INVOKE C9146O "M2" USING X (3:N)
    INVOKE C9146O "MN" USING Z (2:N)
    DISPLAY X " " Z
    STOP RUN.
END PROGRAM N9146OM.
