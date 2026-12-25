*>--- conformance-case
*> id: group_usage_on_a_group
*> rules: [SR-13.18.29.3-1, 2014-SR-13.18.29.2-1,
*>    2002-SR-13.16.27.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.29.3 SR1: "The GROUP-USAGE clause may be specified
*> only if the subject of the entry is a group item that is not
*> strongly typed and not a variable-length group."
*> The control of pb79-group-usage-not-a-group: the same program
*> with the violation removed (the subject is a group item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C080.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 GROUP-USAGE BIT.
          05 E2 PIC 1(3).
       PROCEDURE DIVISION.
           STOP RUN.
