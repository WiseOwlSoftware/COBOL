      *>--- conformance-case
      *> id: pb7920-call-address-of-data
      *> rules: [SR-14.9.4.3-1, 2002-SR-14.8.4.2-1]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7920-call-address-of-program. ISO
      *> §2023:14.9.4.3 SR1: "Identifier-1 shall be defined as an
      *> alphanumeric, national, or program-pointer data item."
      *> ADDRESS OF X references a data-pointer, which is none of
      *> them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL ADDRESS OF X
           STOP RUN.
