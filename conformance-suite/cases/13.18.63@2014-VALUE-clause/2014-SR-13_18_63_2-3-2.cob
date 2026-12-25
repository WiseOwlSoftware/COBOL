      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-3-2
      *> rules: [SR-13.18.63.3-3, 2014-SR-13.18.63.2-3,
      *>    2002-SR-13.16.61.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_63_2-3-2-control
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR3 (§2002:13.16.61.2 SR3 says the same, and
      *> §2023:13.18.63.3 SR3 adds the numeric-edited item): "If a
      *> signed numeric literal is specified, the subject of the entry
      *> shall be a signed numeric data item."
      *> In the range of the condition-name NEG of the unsigned item N
      *> the first literal has no sign and the second has one. Fails if
      *> only the first literal of a range is checked for a sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
<<        88 NEG VALUE 1 THRU +9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
