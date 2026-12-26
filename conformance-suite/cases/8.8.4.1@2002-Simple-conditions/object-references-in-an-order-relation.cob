      *>--- conformance-case
      *> id: object-references-in-an-order-relation
      *> rules: [2002-GR-8.8.4.1.1-p2, 2014-GR-8.8.4.1.1-p2,
      *>    GR-8.8.4.2.1-p3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The operator
      *>    and the class of the operands are in the source"}
      *> control: object-references-in-an-order-relation-control
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1 p2 (§2014:8.8.4.1.1 p2): "a relation condition
      *> involving operands of class pointer or object is a
      *> pointer-or-object-reference relation condition", and
      *> §2023:8.8.4.2.1 p3 has the like. Its format has the operators
      *> of equality and inequality only. The marked relation has two
      *> object references and the operator >. Fails if object
      *> references are taken by the general-relation format and
      *> ordered.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28OBO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE.
       01  O2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           SET O1 O2 TO NULL
<<         IF O1 > O2
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
