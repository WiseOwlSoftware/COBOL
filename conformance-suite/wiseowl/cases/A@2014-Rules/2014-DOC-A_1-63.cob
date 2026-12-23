      *>--- conformance-case
      *> id: 2014-DOC-A_1-63
      *> rules: [2014-DOC-A.1-63]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> continues after a fatal condition and what the receivers hold are
      *> the implementor's. The determination (A.1 item 70 of 2023, shared by
      *> 2014-DOC-A.1-63), no TURN directive and no SIZE ERROR phrase here:
      *>  C   7 * 100 + 45 = 745 is too large for PIC 99: the low-order
      *>      digits 45 are stored and execution goes on.
      *>  B   10 ** -50 is nearer to zero than FLOAT-BINARY-32 permits
      *>      (§2014:14.7.4 no-phrase rule 5): zero, and execution goes on.
      *>  E   10 ** -200 is nearer to zero than +9.9E+99 permits (the same
      *>      rule): the zero image, and execution goes on.
      *>  E   10 ** 200 is farther from zero than it permits: the largest
      *>      value the picture shows, and execution goes on.
      *>  Z   a zero divisor leaves no result to store: the run unit ends,
      *>      so the last DISPLAY is not reached. A compiler that went on
      *>      would print it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 7.
       01 Z PIC 9 VALUE 0.
       01 C PIC 99 VALUE 1.
       01 B USAGE FLOAT-BINARY-32 VALUE 1.5.
       01 E PIC +9.9E+99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE C = A * 100 + 45.
           DISPLAY "C=" C.
           COMPUTE B = 10 ** -50.
           IF B = 0 DISPLAY "B ZERO" ELSE DISPLAY "B NOT ZERO".
           MOVE 1.5 TO E.
           COMPUTE E = 10 ** -200.
           DISPLAY "E=" E.
           MOVE 1.5 TO E.
           COMPUTE E = 10 ** 200.
           DISPLAY "E=" E.
           COMPUTE A = 5 / Z.
           DISPLAY "AFTER ZERO DIVISOR, NOT REACHED".
           STOP RUN.
