      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1-p2
      *> rules: [2002-GR-8.8.4.1.1-p2, 2014-GR-8.8.4.1.1-p2,
      *>    2002-FMT-8.8.4.1.1.1, 2014-FMT-8.8.4.1.1.1,
      *>    FMT-8.8.4.2.2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The USAGE clauses show the class of P1 and P2"}
      *> control: 2002-GR-8_8_4_1_1-p2-control
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1: "a relation condition involving operands of
      *> class pointer or object is a pointer-or-object-reference
      *> relation condition". Its format, format 3 of
      *> §2002:8.8.4.1.1.1 (§2014:8.8.4.1.1.1, §2023:8.8.4.2.2), has
      *> only the operators EQUAL, = and, from 2014, <>. The marked
      *> relation has two data pointers and the operator >, so no
      *> format allows it. Fails if the addresses of the two pointers
      *> are put in an order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X.
       01  P1 USAGE POINTER.
       01  P2 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P1 TO ADDRESS OF X
           SET P2 TO P1
<<         IF P1 > P2
               DISPLAY "RELATION TRUE"
           ELSE
               DISPLAY "RELATION FALSE"
           END-IF
           STOP RUN.
