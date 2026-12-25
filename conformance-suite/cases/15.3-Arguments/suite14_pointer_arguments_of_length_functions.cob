      *>--- conformance-case
      *> id: suite14_pointer_arguments_of_length_functions
      *> rules: [AR-15.3-13, 2002-AR-15.2-12, 2014-AR-15.3-12,
      *>    2002-SR-13.16.58.2-7, 2014-SR-13.18.60.2-8, SR-13.18.60.3-8,
      *>    2002-SR-13.16.58.2-8, 2014-SR-13.18.60.2-9, SR-13.18.60.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.3 AR12: "Pointer. A data item of class pointer shall
      *> be specified. The size associated with the argument may be
      *> used in determining the value of the function."
      *> LENGTH and BYTE-LENGTH take a data item of any class, a
      *> data-pointer and a program-pointer among them. The size is
      *> the implementor's. It is greater than zero, and that of two
      *> data-pointers is the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PTRAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION BYTE-LENGTH (P1) > 0
               AND FUNCTION BYTE-LENGTH (P1) = FUNCTION BYTE-LENGTH (P2)
               DISPLAY "POINTER BYTES"
           ELSE DISPLAY "NO POINTER BYTES" END-IF
           IF FUNCTION LENGTH (P1) > 0
               AND FUNCTION LENGTH (P1) = FUNCTION LENGTH (P2)
               DISPLAY "POINTER LENGTH"
           ELSE DISPLAY "NO POINTER LENGTH" END-IF
           IF FUNCTION BYTE-LENGTH (PP) > 0
               AND FUNCTION LENGTH (PP) > 0
               DISPLAY "PROGRAM-POINTER"
           ELSE DISPLAY "NO PROGRAM-POINTER" END-IF
           STOP RUN.
