*>--- conformance-case
*> id: options_initialize_in_a_function_and_a_method
*> rules: [GR-14.6.2.3.2-p3, GR-14.6.2.3.2-L2.1, GR-14.6.2.3.2-L2.2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.6.2.3.2: "When data in a function, method, or program is placed in the initial state, the following occurs in the order
*> specified": item 1 sets the storage of the sections the INITIALIZE clause of the OPTIONS paragraph names to the fill character,
*> item 2 then initializes the data by the VALUE clause.
*> The local-storage section holds automatic data (§2023:13.6.4 GR1), which "is placed in the initial state every time the function,
*> method, or program in which it is described is activated". So at each of two activations of the function and of the method A,
*> which has no VALUE clause, holds the fill character, and B its value, though both are changed before the return.
*> Fails if the fill is left out in a function or a method, is laid over the VALUE, or is done at the first activation only.
IDENTIFICATION DIVISION.
FUNCTION-ID. OPTINIF.
OPTIONS.
    INITIALIZE LOCAL-STORAGE SECTION TO X"41".
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 A PIC X(3).
01 B PIC X(3) VALUE "VAL".
LINKAGE SECTION.
01 R PIC X(3).
PROCEDURE DIVISION RETURNING R.
FUNCTION-P.
    IF A = ALL X"41" DISPLAY "FUNCTION A IS FILLED"
    ELSE DISPLAY "FUNCTION A IS NOT FILLED" END-IF
    DISPLAY "FUNCTION B IS " B
    MOVE "xxx" TO A B
    MOVE "RET" TO R
    GOBACK.
END FUNCTION OPTINIF.
IDENTIFICATION DIVISION.
CLASS-ID. OPTINIK.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. M1.
OPTIONS.
    INITIALIZE LOCAL-STORAGE SECTION TO X"41".
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 A PIC X(3).
01 B PIC X(3) VALUE "VAL".
PROCEDURE DIVISION.
METHOD-P.
    IF A = ALL X"41" DISPLAY "METHOD A IS FILLED"
    ELSE DISPLAY "METHOD A IS NOT FILLED" END-IF
    DISPLAY "METHOD B IS " B
    MOVE "xxx" TO A B
    GOBACK.
END METHOD M1.
END FACTORY.
END CLASS OPTINIK.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPTINIP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION OPTINIF
    CLASS OPTINIK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    PERFORM 2 TIMES
        MOVE FUNCTION OPTINIF TO X
        DISPLAY X
    END-PERFORM
    PERFORM 2 TIMES
        INVOKE OPTINIK "M1"
    END-PERFORM
    STOP RUN.
END PROGRAM OPTINIP.
