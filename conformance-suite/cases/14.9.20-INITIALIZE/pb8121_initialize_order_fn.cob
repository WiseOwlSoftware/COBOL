      *>--- conformance-case
      *> id: pb8121_initialize_order_fn
      *> rules: [GR-14.9.20.4-3, 2002-GR-14.8.19.3-3,
      *>    2014-GR-14.9.19.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8121. ISO 14.9.20.4 GR3 (2002 14.8.19.3 GR3, 2014
      *> 14.9.19.3 GR3): a separate INITIALIZE statement for each
      *> identifier-1, each with the whole REPLACING phrase. P: f(0)
      *> is 1, so E1(1) is set to 0 twice and E1(2) stays 1. R: E1(2)
      *> is 2, f(2) is 3, so E1(3) becomes 2. C: each separate
      *> statement activates the function in identifier-2, so the
      *> calls give 1, 2, 3, 4. S: the first statement takes E1(f(1))
      *> = E1(2) = 2 into E1(1), the second takes E1(f(2)) = E1(3) =
      *> 3 into E1(4).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8121CT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CALLS PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 L-N PIC 9.
       PROCEDURE DIVISION RETURNING L-N.
           ADD 1 TO CALLS
           MOVE CALLS TO L-N
           GOBACK.
       END FUNCTION PB8121CT.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8121NX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P PIC 9.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           ADD 1 L-P GIVING L-N
           GOBACK.
       END FUNCTION PB8121NX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8121IF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8121CT
           FUNCTION PB8121NX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 PIC 9 OCCURS 4 VALUE 1.
       01 T2 VALUE "ABCD".
          05 E2 PIC X OCCURS 4.
       PROCEDURE DIVISION.
           INITIALIZE E1(1) E1(PB8121NX(E1(1)))
           DISPLAY "P=" T1
           MOVE "1111" TO T1
           INITIALIZE E1(2) E1(PB8121NX(E1(2)))
               REPLACING NUMERIC DATA BY 2
           DISPLAY "R=" T1
           INITIALIZE E1(1) E1(2) E1(3) E1(4)
               REPLACING NUMERIC DATA BY PB8121CT
           DISPLAY "C=" T1
           MOVE "1234" TO T1
           INITIALIZE E1(1) E1(4)
               REPLACING NUMERIC DATA BY E1(PB8121NX(E1(1)))
           DISPLAY "S=" T1
           STOP RUN.
       END PROGRAM PB8121IF.
