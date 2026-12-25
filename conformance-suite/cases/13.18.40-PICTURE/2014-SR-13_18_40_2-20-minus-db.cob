      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-20-minus-db
      *> rules: [2002-SR-13.16.38.2-19, 2014-SR-13.18.40.2-20,
      *>    SR-13.18.40.3-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture-symbols-mutually-exclusive-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR23: "The editing sign control symbols '+',
      *> '-', 'CR', and 'DB' are mutually exclusive in
      *> character-string-1" (§2014:13.18.40.2 SR20 and
      *> §2002:13.16.38.2 SR19 likewise). The marked character-string
      *> has '-' and 'DB' and describes no floating-point item. Another
      *> rule forbids it too: the precedence table gives the two
      *> symbols no order (§2023:13.18.40.6 Table 10), so no program
      *> breaks this rule alone. Each pair of the four symbols has a
      *> test of its own. Fails if the program is accepted with no
      *> diagnostic at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICEX4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-A PIC -9(4)DB.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
