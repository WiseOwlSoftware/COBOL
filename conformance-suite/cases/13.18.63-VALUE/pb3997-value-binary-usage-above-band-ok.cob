*>--- conformance-case
*> id: pb3997-value-binary-usage-above-band-ok
*> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
*>    2002-SR-13.16.61.2-2]
*> accept: {from: 2002}
*> requires: [A.3-16]
*> source-format: free
*>---
      *> The control of pb3997-value-binary-usage-above-band: the same
      *> program without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C25AA4D9BB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BC USAGE BINARY-CHAR VALUE 127.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "DONE"
    STOP RUN.
