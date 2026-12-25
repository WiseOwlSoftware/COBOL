*>--- conformance-case
*> id: pb1127-inspect-boolean-figurative-not-zero-control
*> rules: [SR-14.9.22.3-3, 2014-SR-14.9.21.2-3, 2002-SR-14.8.21.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1127-inspect-boolean-figurative-not-zero:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1127BF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4) VALUE B"0101".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT B TALLYING N FOR ALL ZERO
           IF N = 2
               DISPLAY "N=2"
           END-IF
           STOP RUN.
