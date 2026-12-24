      *>--- conformance-case
      *> id: pb8137_status_packed_integer
      *> rules: [SR-14.9.42.3-2, 2014-SR-14.9.38.2-2,
      *>    2002-SR-14.8.38.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-23]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8137 - which data items a STATUS phrase takes.
      *> §2023:14.9.42.3 SR2 (§2002:14.8.38.2 SR2, §2014:14.9.38.2 SR2):
      *> "Identifier-1 shall reference an integer data item or a data
      *> item with usage display or usage national."
      *> SV is packed decimal and an integer: accepted, and the run unit
      *> ends normally with the status 0. The item that is no integer is
      *> refused: pb8137-status-packed-not-integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8137C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SV PIC 99 PACKED-DECIMAL VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN WITH NORMAL STATUS SV.
