*>--- conformance-case
*> id: pb79-group-usage-not-a-group
*> rules: [SR-13.18.29.3-1, 2014-SR-13.18.29.2-1,
*>    2002-SR-13.16.27.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: group_usage_on_a_group
*> source-format: free
*>---
      *> ISO 13.18.29.3 SR1: "The GROUP-USAGE clause may be specified only if the subject of the entry is a group
      *> item" - an entry with a PICTURE clause is elementary. kb/Work PB79.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB79N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC 1(3) GROUP-USAGE BIT. *> <<
       PROCEDURE DIVISION.
           STOP RUN.
