*>--- conformance-case
*> id: pb9231-all-of-an-all-literal
*> rules: [SR-8.3.3.6.3-2]
*> source-format: free
*> portable: unverified
*>---
*> ISO §2023:8.3.3.6.3 SR2: "Literal-1 shall be an alphanumeric, boolean, or national literal, any of which
*> may be a concatenation expression. The literal shall be neither a figurative constant nor a zero-length
*> literal." 
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL ALL "A" TO A.
           STOP RUN.
