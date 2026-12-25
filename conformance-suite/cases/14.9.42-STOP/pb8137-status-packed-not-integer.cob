      *>--- conformance-case
      *> id: pb8137-status-packed-not-integer
      *> rules: [SR-14.9.42.3-2, 2014-SR-14.9.38.2-2,
      *>    2002-SR-14.8.38.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb8137-status-packed-not-integer-control
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> kb/Work PB8137 - which data items a STATUS phrase takes.
      *> §2023:14.9.42.3 SR2 (§2002:14.8.38.2 SR2, §2014:14.9.38.2 SR2):
      *> "Identifier-1 shall reference an integer data item or a data
      *> item with usage display or usage national."
      *> SV is packed decimal, so it is neither, and 9V9 is no integer:
      *> refused. The control, an integer of the same usage, is
      *> pb8137_status_packed_integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8137N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SV PIC 9V9 PACKED-DECIMAL VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
<<         STOP RUN WITH NORMAL STATUS SV.
