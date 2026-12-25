      *>--- conformance-case
      *> id: pb456-set-object-ref-numeric-sender
      *> rules: [SR-14.9.39.3-9, 2014-SR-14.9.35.2-9,
      *>    2002-SR-14.8.35.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb456-set-object-ref-numeric-sender-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR9. The receiver of the marked SET statement
      *> is an object reference, and the sender is a numeric data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB456N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 U2 USAGE OBJECT REFERENCE.
       01 N4 PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET U TO N4
           DISPLAY "DONE"
           STOP RUN.
