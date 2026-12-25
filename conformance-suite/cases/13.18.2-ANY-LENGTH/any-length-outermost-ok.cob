*>--- conformance-case
*> id: any-length-outermost-ok
*> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
*>    2002-SR-13.16.2.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of any-length-outermost: the same program without the
      *> violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C21AC8F796.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X.
PROCEDURE DIVISION USING L.
MAIN.
    DISPLAY "DONE".
           STOP RUN.
END PROGRAM C21AC8F796.
