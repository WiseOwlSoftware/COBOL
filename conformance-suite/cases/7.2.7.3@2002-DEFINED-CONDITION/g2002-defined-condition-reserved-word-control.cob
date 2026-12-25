*>--- conformance-case
*> id: g2002-defined-condition-reserved-word-control
*> rules: [2002-SR-7.2.7.3.2-1]
*> accept: [2002]
*> source-format: free
*>---
*> The control of g2002-defined-condition-reserved-word:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. DFCRSVBK.
PROCEDURE DIVISION.
MAIN-P.
>>IF PROPAGATEX IS NOT DEFINED
    DISPLAY "OK"
>>END-IF
    STOP RUN.
