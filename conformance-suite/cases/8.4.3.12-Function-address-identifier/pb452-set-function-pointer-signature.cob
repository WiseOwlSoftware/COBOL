*>--- conformance-case
*> id: pb452-set-function-pointer-signature
*> rules: [GR-8.4.3.12.4-3, SR-14.9.39.3-20, GR-14.9.39.4-14,
*>    2014-SR-14.9.35.2-20, 2014-GR-13.18.60.3-25, 2014-GR-14.9.35.3-14,
*>    GR-13.18.60.4-26]
*> flag: {kind: syntax, at: {from: 2014}, why: "§2023:14.9.39.3 SR20: the
*>    function prototypes of the two pointers shall have the same signature"}
*> control: pb452_set_function_pointer
*> source-format: free
*>---
*> ISO 1989:2023 14.9.39.3 SR20, last sentence - "The function-prototypes associated with identifier-12 and
*> identifier-13 shall have the same signature." FPD is restricted to NSDBL (one USING formal) and FPZ to
*> NSZERO (none), so neither the pointer-to-pointer copy nor the ADDRESS OF FUNCTION sender conforms.
*> COBOL1959 (the one code SR20 and SR22 share - kb/Work PB817). kb/Work PB452.
IDENTIFICATION DIVISION.
FUNCTION-ID. NSDBL.
DATA DIVISION.
LINKAGE SECTION.
01 L-ARG PIC S9(4).
01 L-RES PIC S9(9).
PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
    COMPUTE L-RES = L-ARG * 2
    GOBACK.
END FUNCTION NSDBL.
IDENTIFICATION DIVISION.
FUNCTION-ID. NSZERO.
DATA DIVISION.
LINKAGE SECTION.
01 L-RES PIC S9(9).
PROCEDURE DIVISION RETURNING L-RES.
    MOVE 0 TO L-RES
    GOBACK.
END FUNCTION NSZERO.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGFP04.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION NSDBL
    FUNCTION NSZERO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FPD USAGE FUNCTION-POINTER TO NSDBL.
01 FPZ USAGE FUNCTION-POINTER TO NSZERO.
PROCEDURE DIVISION.
MAIN.
    SET FPD TO FPZ *> <<
    STOP RUN.
END PROGRAM NEGFP04.
