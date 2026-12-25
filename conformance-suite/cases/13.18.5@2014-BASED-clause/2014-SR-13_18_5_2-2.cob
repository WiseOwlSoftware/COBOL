      *>--- conformance-case
      *> id: 2014-SR-13_18_5_2-2
      *> rules: [SR-13.18.5.3-2, 2014-SR-13.18.5.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_5_2-2-ok
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.5.3 SR2: "The subject of the entry shall not be a
      *> dynamic-length elementary item or a variable-length group."
      *> (§2014:13.18.5.2 SR2 says the same.)
      *> This leg: a dynamic-length elementary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSDYN.
      * SR2: a dynamic-length elementary item.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 X PIC X DYNAMIC LENGTH BASED.
       PROCEDURE DIVISION.
           STOP RUN.
