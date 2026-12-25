*>--- conformance-case
*> id: set_unrestricted_program_pointer_to_a_restricted_one
*> rules: [SR-14.9.39.3-22, 2014-SR-14.9.35.2-22, 2002-SR-14.8.35.2-21]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.39.3 SR22 (§2014:14.9.35.2 SR22, §2002:14.8.35.2 SR21): "If
*> identifier-7 references a restricted program-pointer" its sender is limited.
*> PU is not restricted, so the rule limits nothing, and PU takes the address
*> that the restricted pointer PR holds: the two are equal, and CALL PU runs
*> the program.
*> Fails if a pair of pointers of which one is restricted is refused, as SR19
*> refuses it for data-pointers.
IDENTIFICATION DIVISION.
PROGRAM-ID. SETPUPT IS PROTOTYPE.
PROCEDURE DIVISION.
END PROGRAM SETPUPT.
IDENTIFICATION DIVISION.
PROGRAM-ID. SETPUPM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM SETPUPT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PPT TYPEDEF USAGE PROGRAM-POINTER TO SETPUPT.
01 PR TYPE PPT.
01 PU USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN-P.
    SET PU TO NULL
    SET PR TO ADDRESS OF PROGRAM SETPUPT
    SET PU TO PR
    IF PU = PR AND PU NOT = NULL
        DISPLAY "EQUAL"
    ELSE
        DISPLAY "NOT EQUAL"
    END-IF
    CALL PU
    STOP RUN.
END PROGRAM SETPUPM.
IDENTIFICATION DIVISION.
PROGRAM-ID. SETPUPT.
PROCEDURE DIVISION.
SUB-P.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM SETPUPT.
