*>--- conformance-case
*> id: pb9146_slice_method_of_the_objects_class
*> rules: [GR-9.3.6-L3.3, GR-9.3.6-p8, GR-9.3.6-L2.6]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> WiseOwl COBOL's reading (docs/conformance, D-RM1): the PICTURE clause of a slice is as many repetitions of the symbol of its
*> category as it has positions, so a slice conforms to an elementary formal parameter of its class, category, usage and length.
*> "It is the class of the actual object referenced at runtime that is used in resolving a method invocation" (9.3.6). The class of the
*> reference, C9146G, has a method MX with a group formal parameter, which a slice does not match. The object is of the class C9146E,
*> which inherits it and has a method MX with an elementary formal parameter PIC X(4), which a slice of 4 positions matches.
*> DERIVATION (X = "abcdefg" before each leg):
*>   X (2:4)          -> E:bcde, and X is "aEEEEfg"
*>   X (2:N), N = 4   -> the same: the evaluated length decides when the statement runs
*>   X (2:N), N = 3   -> neither method matches: EC-OO-METHOD, X unchanged
*>   X (2:4) on an object of C9146G -> EC-OO-METHOD
>>TURN EC-OO CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. C9146G INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MX.
DATA DIVISION.
LINKAGE SECTION.
01 L.
   05 L1 PIC X(4).
PROCEDURE DIVISION USING BY REFERENCE L.
    DISPLAY "G:" L "|"
    MOVE ALL "G" TO L.
END METHOD MX.
END OBJECT.
END CLASS C9146G.
IDENTIFICATION DIVISION.
CLASS-ID. C9146E INHERITS FROM C9146G.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C9146G.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MX.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(4).
PROCEDURE DIVISION USING BY REFERENCE L.
    DISPLAY "E:" L "|"
    MOVE ALL "E" TO L.
END METHOD MX.
END OBJECT.
END CLASS C9146E.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146HM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C9146G
    CLASS C9146E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE C9146G.
01 N PIC 9 VALUE 4.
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
    INVOKE C9146E "NEW" RETURNING O
    INVOKE O "MX" USING X (2:4)
    DISPLAY X
    MOVE "abcdefg" TO X
    INVOKE O "MX" USING X (2:N)
    DISPLAY X
    MOVE "abcdefg" TO X
    MOVE 3 TO N
    INVOKE O "MX" USING X (2:N)
    DISPLAY X
    INVOKE C9146G "NEW" RETURNING O
    INVOKE O "MX" USING X (2:4)
    DISPLAY X
    STOP RUN.
END PROGRAM N9146HM.
