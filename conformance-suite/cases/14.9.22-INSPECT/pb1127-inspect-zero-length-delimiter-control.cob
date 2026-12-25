*>--- conformance-case
*> id: pb1127-inspect-zero-length-delimiter-control
*> rules: [SR-14.9.22.3-3, 2014-SR-14.9.21.2-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of
*> pb1127-inspect-zero-length-delimiter:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1127ZD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X TALLYING N FOR CHARACTERS BEFORE "X"
           IF N = 2
               DISPLAY "N=2"
           END-IF
           STOP RUN.
