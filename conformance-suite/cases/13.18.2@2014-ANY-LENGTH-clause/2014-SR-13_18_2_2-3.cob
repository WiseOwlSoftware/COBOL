      *>--- conformance-case
      *> id: 2014-SR-13_18_2_2-3
      *> rules: [SR-13.18.2.3-3, 2014-SR-13.18.2.2-3,
      *>    2002-SR-13.16.2.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_2_2-3-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR3: "If the source element containing the ANY
      *> LENGTH clause is a contained program or is a method, the subject
      *> of the entry shall be referenced in its procedure division header
      *> as either: a) a formal parameter with the BY REFERENCE phrase, or
      *> b) the returning item." (§2002:13.16.2.2 SR2 and §2014:13.18.2.2
      *> SR3 say the same.)
      *> L is in the linkage section of a contained program and the header
      *> names K alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALUNREF.
      * SR3: contained program, subject not in the header.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 L PIC X ANY LENGTH.
       01 K PIC X(3).
       PROCEDURE DIVISION USING K.
           EXIT PROGRAM.
       END PROGRAM SUB.
       END PROGRAM ALUNREF.
