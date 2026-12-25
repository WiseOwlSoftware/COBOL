*>--- conformance-case
*> id: pb1507-function-without-end-marker-control
*> rules: [FMT-10.6.1, 2014-FMT-10.6.1, 2002-FMT-10.5.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1507-function-without-end-marker: the function definition ends with its END FUNCTION marker.
IDENTIFICATION DIVISION.
PROGRAM-ID. FNE1507MK.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM FNE1507MK.
IDENTIFICATION DIVISION. *> <<
FUNCTION-ID. FNE1507K.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
MAIN-P.
    MOVE 1 TO R
    GOBACK.
END FUNCTION FNE1507K.
