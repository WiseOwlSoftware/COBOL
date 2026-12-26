*>--- conformance-case
*> id: program-without-end-marker-before-a-class-control
*> rules: [2002-SR-10.6.2-1, 2014-SR-10.7.2-1, SR-10.7.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of program-without-end-marker-before-a-class: the same program with its END PROGRAM marker.
IDENTIFICATION DIVISION. *> <<
PROGRAM-ID. NOENDPK.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM NOENDPK.
IDENTIFICATION DIVISION.
CLASS-ID. NOENDCK.
END CLASS NOENDCK.
