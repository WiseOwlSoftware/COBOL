*>--- conformance-case
*> id: g2002-define-reserved-word-control
*> rules: [2002-SR-7.2.9.2-1]
*> accept: [2002]
*> source-format: free
*>---
*> The control of g2002-define-reserved-word:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. DFNRSVBK.
PROCEDURE DIVISION.
MAIN-P.
>>DEFINE PROPAGATEX AS 1
    DISPLAY "OK"
    STOP RUN.
