*>--- conformance-case
*> id: pb488-cond-var-variable-length-group-dynamic-length
*> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb488-cond-var-variable-length-group-dynamic-length-ok
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:13.16.3 SR24 h) (§2014:13.16.2 SR24 h)): a condition-name may not be associated with "A variable-length
*> group." §2023:8.5.1.12.1: "A variable-length group is a group item whose data description has at least one
*> dynamic-length elementary item or dynamic-capacity table as a subordinate item." G has the first of the two.
*> Fails if only a dynamic-capacity table is looked for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-VLG-DYNLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "AB".  *> <<
          05 D PIC X DYNAMIC LENGTH LIMIT IS 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
