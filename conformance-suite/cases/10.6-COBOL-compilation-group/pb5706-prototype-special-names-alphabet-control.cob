*>--- conformance-case
*> id: pb5706-prototype-special-names-alphabet-control
*> rules: [SR-10.6.2-4, 2002-SR-10.5.2-5, 2014-SR-10.6.2-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of pb5706-prototype-special-names-alphabet:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRANK IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       PROCEDURE DIVISION USING P1.
       END PROGRAM PRANK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRANMK.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PRANMK.
