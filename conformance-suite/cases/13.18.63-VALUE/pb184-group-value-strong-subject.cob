*>--- conformance-case
*> id: pb184-group-value-strong-subject
*> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1,
*>    2002-SR-13.16.61.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb184-group-value-strong-subject-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR1: "The subject of the entry shall not be a
      *> strongly-typed group item or a variable-length group."
      *> (§2002:13.16.61.2 SR1 says the same of the strongly-typed group
      *> item.)
      *> GS takes the strong type ST, so it is a strongly-typed group item;
      *> its VALUE clause is the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST IS TYPEDEF STRONG.
          05 SX PIC X(2).
          05 SY PIC X(2).
       01 GS TYPE ST VALUE "ABCD". *> <<
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY SX OF GS
           STOP RUN.
