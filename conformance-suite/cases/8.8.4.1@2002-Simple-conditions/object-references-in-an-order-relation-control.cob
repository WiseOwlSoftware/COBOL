      *>--- conformance-case
      *> id: object-references-in-an-order-relation-control
      *> rules: [2002-GR-8.8.4.1.1-p2, 2014-GR-8.8.4.1.1-p2,
      *>    GR-8.8.4.2.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of object-references-in-an-order-relation: the
      *> same program with the operator =. Both references are null.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28OBK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O1 USAGE OBJECT REFERENCE.
       01  O2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           SET O1 O2 TO NULL
           IF O1 = O2
               DISPLAY "TRUE"
           ELSE
               DISPLAY "FALSE"
           END-IF
           STOP RUN.
