      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1-p2
      *> rules: [2002-GR-8.8.4.1.1-p2, 2014-GR-8.8.4.1.1-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014], why: "The
      *>    operator and the class of the operand are in the source"}
      *> control: 2002-GR-8_8_4_1_1-p2-control
      *>---
      *> §2002:8.8.4.1.1 p2: "a relation condition involving operands of
      *> class pointer or object is a pointer-or-object-reference
      *> relation condition", whose format has the operators of
      *> equality and inequality only (§2002:8.8.4.1.1.1 format 3). So
      *> the marked relation is refused. Fails if a pointer is taken by
      *> the general-relation format and its address is ordered.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       PROCEDURE DIVISION.
           SET P1 TO NULL.
<<         IF P1 > NULL
               DISPLAY "POINTER REL"
           END-IF
           STOP RUN.
