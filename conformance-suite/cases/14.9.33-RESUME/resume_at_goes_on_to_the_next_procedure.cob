*>--- conformance-case
*> id: resume_at_goes_on_to_the_next_procedure
*> rules: [2002-GR-14.8.31.3-3, 2014-GR-14.9.31.3-3, GR-14.9.33.4-3]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.33.4 GR3 (§2014:14.9.31.3 GR3, §2002:14.8.31.3 GR3): "control is transferred to procedure-name-1 as
*> if a GO TO procedure-name-1 were executed." After its last statement procedure-name-1, P2, is followed by P3, as
*> after a GO TO statement: nothing returns control. A compiler that performs P2 and comes back shows CAME BACK,
*> from the next paragraph of the declarative section, or NOT REACHED, from the statement after the COMPUTE.
>>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RSMNEXTP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Z PIC 9 VALUE 0.
01 Q PIC 9 VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
H1.
    DISPLAY "HANDLER"
    RESUME AT P2.
H2.
    DISPLAY "CAME BACK".
END DECLARATIVES.
MAIN-S SECTION.
P1.
    COMPUTE Q = 1 / Z
    DISPLAY "NOT REACHED"
    STOP RUN.
P2.
    DISPLAY "P2".
P3.
    DISPLAY "P3"
    STOP RUN.
