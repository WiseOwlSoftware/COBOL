*>--- conformance-case
*> id: conditional_compilation
*> rules: [GR-7.3.16.4-2, FMT-7.3.16.2, GR-7.3.5-p1, 2014-GR-7.3.4-p1,
*>    2014-SR-7.3.2-1, 2014-GR-7.3.14.3-2, 2014-FMT-7.3.14.1,
*>    SR-7.3.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> ISO 7.3.11 / 7.3.16 — conditional compilation: >>DEFINE + >>IF/>>ELSE/>>END-IF defined-condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCTEST.
       PROCEDURE DIVISION.
       MAIN.
>>DEFINE DBG AS 1
>>IF DBG IS DEFINED
           DISPLAY "DEBUG-ON".
>>ELSE
           DISPLAY "DEBUG-OFF".
>>END-IF
           STOP RUN.
