      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-2-3
      *> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
      *>    2002-SR-13.16.2.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_2_2-2-3-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR2: "The ANY LENGTH clause may be specified only
      *> in an elementary level 1 entry in the linkage section of a
      *> function, of a contained program, or of a method that is not a
      *> property method." (§2002:13.16.2.2 SR1 and §2014:13.18.2.2 SR2 say
      *> the same.)
      *> This leg: the entry is at level 05, subordinate to a group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMAIN.
      * 2014 13.18.2.2 SR2: ANY LENGTH on an elementary item that is
      * not at level 1. Refused.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "MAIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
<<        05 L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING G.
           EXIT PROGRAM.
       END PROGRAM SUB.
       END PROGRAM ALMAIN.
