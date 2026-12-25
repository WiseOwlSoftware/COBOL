*>--- conformance-case
*> id: goback_with_error_in_a_called_program
*> rules: [GR-14.9.18.4-7]
*> accept: {from: 2023}
*> requires: [A.3-44]
*> termination: normal
*> source-format: free
*>---
*> §2023:14.9.18.4 GR7: "If the GOBACK is executing in a main program and the
*> ERROR phrase is specified, the operating system will indicate an error
*> termination of the run unit". GOBKERSB is not the main program, so its
*> GOBACK WITH ERROR returns to the caller and indicates nothing; the STOP RUN
*> without a status phrase then ends the run unit normally.
*> Fails if every GOBACK WITH ERROR sets the error indication of the run unit.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBKERCM.
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "GOBKERSB"
    DISPLAY "BACK IN THE MAIN PROGRAM"
    STOP RUN.
END PROGRAM GOBKERCM.
IDENTIFICATION DIVISION.
PROGRAM-ID. GOBKERSB.
PROCEDURE DIVISION.
SUB-PARA.
    DISPLAY "CALLED"
    GOBACK WITH ERROR.
END PROGRAM GOBKERSB.
