*>--- conformance-case
*> id: l1-display-program-pointer-operand-control
*> rules: [SR-13.18.60.3-8, SR-14.9.11.3-1, 2014-SR-14.9.10.2-1,
*>    2002-SR-14.8.10.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of l1-display-program-pointer-operand: the marked
*> statement displays an alphanumeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPPGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PP USAGE PROGRAM-POINTER.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X *> <<
           STOP RUN.
