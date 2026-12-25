*>--- conformance-case
*> id: pb488-cond-var-variable-length-group-dynamic-length
*> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb488-cond-var-variable-length-group-dynamic-length-ok
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:13.16.3 SR24 (§2014:13.16.2 SR24): a condition-name may be associated
*> with any data description entry that contains a level-number except "h) A
*> variable-length group." §2023:8.5.1.12.1: such a group "has at least one
*> dynamic-length elementary item or dynamic-capacity table as a subordinate
*> item". D is a dynamic-length elementary item. A compiler that looks for a
*> dynamic-capacity table only accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-VLG-DYNLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "AB".  *> <<
          05 D PIC X DYNAMIC LENGTH LIMIT IS 5.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
