      *>--- conformance-case
      *> id: boolean-items-in-an-order-relation
      *> rules: [2002-GR-8.8.4.1.1-p2, 2014-GR-8.8.4.1.1-p2,
      *>    GR-8.8.4.2.1-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}, why: "The
      *>    operator and the class of the operands are in the source"}
      *> control: boolean-items-in-an-order-relation-control
      *>---
      *> §2002:8.8.4.1.1 p2 (§2023:8.8.4.2.1): "A relation condition
      *> involving operands of class boolean is a boolean relation
      *> condition", whose format has the operators of equality and
      *> inequality only (§2002:8.8.4.1.1.1 format 2). So the marked
      *> relation is refused. Fails if boolean items are taken by the
      *> general-relation format and ordered.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B1 PIC 1(4) VALUE B"0110".
       01  B2 PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF B1 < B2
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
