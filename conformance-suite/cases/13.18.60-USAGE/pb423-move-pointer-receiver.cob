      *>--- conformance-case
      *> id: pb423-move-pointer-receiver
      *> rules: [SR-14.9.25.3-1, 2014-SR-14.9.24.2-1,
      *>    2002-SR-14.8.24.2-1, SR-13.18.60.3-9,
      *>    2014-SR-13.18.60.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: move-pointer-sender-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR1: "The class of identifier-1 or
      *> identifier-2 shall not be index, message-tag, object, or
      *> pointer." §2014:14.9.24.2 SR1 and §2002:14.8.24.2 SR1 say the
      *> same of index, object and pointer.
      *> P, the receiving item, is of class pointer, and A may be sent
      *> to an alphanumeric item. Fails if only the class of the
      *> sending item is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB423PTRRECV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
<<         MOVE A TO P
           STOP RUN.
