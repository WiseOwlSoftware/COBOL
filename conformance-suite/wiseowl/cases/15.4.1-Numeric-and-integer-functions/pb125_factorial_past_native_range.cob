*>--- conformance-case
*> id: pb125_factorial_past_native_range
*> rules: [RV-15.4.1-p5, DOC-A.1-179]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB125 - the size limit of native arithmetic is WiseOwl COBOL's determination: a value past 10 ** 6145 in
      *> magnitude is the size error condition (DOC-A.1-179; §2023:14.7.5). 2200! has 6400 digits: the SIZE ERROR phrase
      *> is taken and R keeps its value 7. An implementation with a higher limit stores 1, which the standard permits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB125FR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(31) VALUE 7.
       01 N PIC 9(4) VALUE 2200.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL(N) / FUNCTION FACTORIAL(N)
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           IF R = 7 DISPLAY "R UNCHANGED" ELSE DISPLAY "R CHANGED" END-IF
           STOP RUN.
