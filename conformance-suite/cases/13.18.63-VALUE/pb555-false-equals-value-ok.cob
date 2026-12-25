*>--- conformance-case
*> id: pb555-false-equals-value-ok
*> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
*>    2002-SR-13.16.61.2-19]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb555-false-equals-value: the same program without
      *> the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. C203C2F543.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC 9 VALUE 1.
   88 CN VALUE 1 WHEN SET TO FALSE IS 2.
PROCEDURE DIVISION.
    IF CN DISPLAY "Y" ELSE DISPLAY "N" END-IF.
    STOP RUN.
