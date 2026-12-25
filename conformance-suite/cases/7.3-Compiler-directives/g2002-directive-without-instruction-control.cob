*>--- conformance-case
*> id: g2002-directive-without-instruction-control
*> rules: [SR-7.3.3-5, 2014-SR-7.3.2-5, 2002-SR-7.2.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of g2002-directive-without-instruction:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. DIRNOINBK.
PROCEDURE DIVISION.
MAIN-P.
>>PAGE
    DISPLAY "OK"
    STOP RUN.
