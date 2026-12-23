      *>--- conformance-case
      *> id: pb7920-initialize-replacing-address-class
      *> rules: [SR-14.9.20.3-4, 2002-SR-14.8.19.2-3]
      *> source-format: fixed
      *>---
      *> The refusals beside
      *> pb7920-initialize-replacing-address-view-self. ISO
      *> §2023:14.9.20.3 SR4: "For each of the other categories
      *> specified in the REPLACING phrase, a MOVE statement with
      *> identifier-2 or literal-1 as the sending item and an item of
      *> the specified category as the receiving operand shall be
      *> valid." An address-identifier is a data item of class
      *> pointer, which no MOVE statement sends to an alphanumeric
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "ABC".
       01  Y PIC X(3).
       PROCEDURE DIVISION.
           INITIALIZE Y REPLACING ALPHANUMERIC DATA BY ADDRESS OF X
           STOP RUN.
