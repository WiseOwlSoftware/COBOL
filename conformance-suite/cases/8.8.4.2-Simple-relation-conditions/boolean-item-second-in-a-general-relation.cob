      *>--- conformance-case
      *> id: boolean-item-second-in-a-general-relation
      *> rules: [SR-8.8.4.2.3-2, 2002-SR-8.8.4.1.1.2-2,
      *>    2014-SR-8.8.4.1.1.2-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: boolean-item-second-in-a-general-relation-control
      *>---
      *> §2023:8.8.4.2.3 SR2: "All identifiers shall be of class
      *> alphabetic, alphanumeric, index, national, or numeric or shall
      *> be strongly-typed group items." The first identifier is
      *> alphanumeric and the second is boolean. The other order is in
      *> boolean-item-in-a-general-relation. Fails if the class of
      *> identifier-1 alone is asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLREL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1 USAGE DISPLAY VALUE B"1".
       01 X PIC X VALUE "1".
       PROCEDURE DIVISION.
<<         IF X = B
               DISPLAY "EQUAL"
           END-IF
           STOP RUN.
