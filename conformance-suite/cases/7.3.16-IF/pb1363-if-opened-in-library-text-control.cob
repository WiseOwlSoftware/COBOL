*>--- conformance-case
*> id: pb1363-if-opened-in-library-text-control
*> rules: [SR-7.3.16.3-7, FMT-7.3.16.2, 2014-SR-7.3.14.2-7,
*>    2002-SR-7.2.13.2-7]
*> accept: {from: 2002}
*> source-format: free
*> files: [PB1363IF.cpy]
*>---
*> The control of pb1363-if-opened-in-library-text:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1363N13K.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
           CONTINUE.
           DISPLAY "MID".
           STOP RUN.
