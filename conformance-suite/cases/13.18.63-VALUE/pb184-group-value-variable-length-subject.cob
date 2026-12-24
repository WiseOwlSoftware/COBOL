*>--- conformance-case
*> id: pb184-group-value-variable-length-subject
*> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb184-group-value-variable-length-subject-ok
*> requires: [A.4.4]
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR1: "The subject of the entry shall not be a
      *> strongly-typed group item or a variable-length group." GV holds a
      *> dynamic-capacity table, so it is a variable-length group; its
      *> VALUE clause is the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GV VALUE "ABCDE". *> <<
          05 GB PIC X OCCURS DYNAMIC CAPACITY IN GCAP FROM 1 TO 5.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
