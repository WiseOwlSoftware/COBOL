*>--- conformance-case
*> id: end-class-name-of-a-later-class-control
*> rules: [SR-10.7.3-4, 2014-SR-10.7.2-4, 2002-SR-10.6.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of end-class-name-of-a-later-class: the first end marker names the first class.
IDENTIFICATION DIVISION.
CLASS-ID. ENDCLTCA.
END CLASS ENDCLTCA.
IDENTIFICATION DIVISION.
CLASS-ID. ENDCLTCB.
END CLASS ENDCLTCB.
IDENTIFICATION DIVISION.
PROGRAM-ID. ENDCLTC.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM ENDCLTC.
