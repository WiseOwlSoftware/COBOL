      *>--- conformance-case
      *> id: 2014-SR-13_18_5_2-2-2
      *> rules: [SR-13.18.5.3-2, 2014-SR-13.18.5.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_5_2-2-2-ok
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.5.3 SR2 (§2014:13.18.5.2 SR2): "The subject of the
      *> entry shall not be a dynamic-length elementary item or a
      *> variable-length group." A dynamic-capacity table subordinate to
      *> G makes it one (§2023:8.5.1.12.1). Fails if only a
      *> dynamic-length elementary item is looked for in the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSTAB.
      * SR2: variable-length group by a dynamic-capacity table.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 G BASED.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN C.
       PROCEDURE DIVISION.
           STOP RUN.
