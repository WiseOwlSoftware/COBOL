*>--- conformance-case
*> id: initialize_program_pointer_and_national_edited
*> rules: [2002-GR-14.8.19.3-6, 2014-GR-14.9.19.3-6, GR-14.9.20.4-6, 2002-SR-13.16.58.2-7,
*>    2014-SR-13.18.60.2-8, SR-13.18.60.3-8, SR-14.9.20.3-1, 2002-SR-14.8.19.2-1, 2014-SR-14.9.19.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.20.4 GR6 (§2014:14.9.19.3 GR6, §2002:14.8.19.3 GR6): without the VALUE and REPLACING phrases the
*> sending operand of a receiving operand of the category national-edited is the figurative constant national
*> SPACES, and of the category program-pointer the predefined address NULL.
*> NE is edited when the spaces are moved to it, so the slash stays.
*> A compiler that leaves the items as they are displays AB/CD and SET.
IDENTIFICATION DIVISION.
PROGRAM-ID. INIPPNE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NE PIC N(2)/N(2) USAGE NATIONAL.
01 PP USAGE PROGRAM-POINTER.
01 X PIC X(5).
PROCEDURE DIVISION.
M-P.
    MOVE N"ABCD" TO NE
    SET PP TO ADDRESS OF PROGRAM "INIPPNS"
    PERFORM SHOW
    INITIALIZE NE PP
    PERFORM SHOW
    STOP RUN.
SHOW.
    MOVE FUNCTION DISPLAY-OF(NE) TO X
    IF PP = NULL
        DISPLAY "[" X "] NULL"
    ELSE
        DISPLAY "[" X "] SET"
    END-IF.
END PROGRAM INIPPNE.
IDENTIFICATION DIVISION.
PROGRAM-ID. INIPPNS.
PROCEDURE DIVISION.
    GOBACK.
END PROGRAM INIPPNS.
