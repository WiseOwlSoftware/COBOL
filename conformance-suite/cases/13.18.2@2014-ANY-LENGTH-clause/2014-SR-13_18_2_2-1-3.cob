      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-1-3
      *> rules: [SR-13.18.2.3-1, 2014-SR-13.18.2.2-1,
      *>    2002-SR-13.16.2.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_2_2-1-3-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR1: "A PICTURE clause shall be specified for the
      *> subject of the entry. The character-string specified in that
      *> PICTURE clause shall be one instance of the picture symbol 'N',
      *> 'X', or '1'." (§2002:13.16.2.2 SR4 and §2014:13.18.2.2 SR1 say the
      *> same.)
      *> This leg: no PICTURE clause is specified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNOPIC.
      * SR1: no PICTURE clause.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 L ANY LENGTH.
       PROCEDURE DIVISION USING L.
           EXIT PROGRAM.
       END PROGRAM SUB.
       END PROGRAM ALNOPIC.
