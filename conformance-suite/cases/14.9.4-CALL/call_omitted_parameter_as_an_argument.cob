*>--- conformance-case
*> id: call_omitted_parameter_as_an_argument
*> rules: [2002-GR-14.8.4.3-12, 2014-GR-14.9.4.3-12, GR-14.9.4.4-12, 2002-GR-14.1.3-3, 2014-GR-14.2.3-3, GR-14.2.3-3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.4.4 GR12 (§2014:14.9.4.3 GR12, §2002:14.8.4.3 GR12): "If a parameter for which the omitted-argument
*> condition is true is referenced in a called program, except as an argument or in the omitted-argument
*> condition, the EC-PROGRAM-ARG-OMITTED exception condition is set to exist."
*> COPAS has checking of the condition. It names its omitted parameter X in the omitted-argument condition, then
*> as an argument, which sets no condition, and then in two MOVE statements, as the sending and as the receiving
*> operand, which both do.
*> A compiler that takes no notice of the exception displays RAISED before the first MOVE statement; one that sets no
*> condition never displays it, and one that checks only where the value is read displays it once.
>>TURN EC-PROGRAM-ARG-OMITTED CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. COPAM.
PROCEDURE DIVISION.
P1.
    CALL "COPAS" AS NESTED USING OMITTED
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. COPAS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(3).
LINKAGE SECTION.
01 X PIC X(3).
PROCEDURE DIVISION USING OPTIONAL X.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-PROGRAM-ARG-OMITTED.
D-P.
    DISPLAY "RAISED"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
P2.
    IF X IS OMITTED
        DISPLAY "X IS OMITTED"
    END-IF
    CALL "COPAT" AS NESTED USING X
    DISPLAY "MOVE"
    MOVE X TO W
    DISPLAY "STORE"
    MOVE "ABC" TO X
    DISPLAY "END"
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. COPAT.
DATA DIVISION.
LINKAGE SECTION.
01 Y PIC X(3).
PROCEDURE DIVISION USING OPTIONAL Y.
P3.
    IF Y IS OMITTED
        DISPLAY "Y IS OMITTED"
    END-IF
    GOBACK.
END PROGRAM COPAT.
END PROGRAM COPAS.
END PROGRAM COPAM.
