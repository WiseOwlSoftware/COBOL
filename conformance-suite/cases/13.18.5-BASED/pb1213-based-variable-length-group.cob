*>--- conformance-case
*> id: pb1213-based-variable-length-group
*> rules: [SR-13.18.5.3-2, 2014-SR-13.18.5.2-2]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb1213-based-variable-length-group-ok
*> requires: [A.4.5]
*> source-format: free
*>---
      *> §2023:13.18.5.3 SR2: "The subject of the entry shall not be a
      *> dynamic-length elementary item or a variable-length group."
      *> (§2014:13.18.5.2 SR2 says the same.)
      *> This leg: a variable-length group, one that holds a dynamic-length
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1213BV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G BASED. *> <<
          05 A PIC X(3).
          05 GS.
             10 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           DISPLAY "DONE".
           STOP RUN.
