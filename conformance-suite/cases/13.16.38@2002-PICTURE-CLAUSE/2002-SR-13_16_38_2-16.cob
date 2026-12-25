      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-16
      *> rules: [2002-SR-13.16.38.2-16, 2014-SR-13.18.40.2-17,
      *>    SR-13.18.40.3-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture-symbols-mutually-exclusive-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR20: "The symbol 'V' and the symbol '.' are
      *> mutually exclusive in character-string-1" (§2014:13.18.40.2
      *> SR17 and §2002:13.16.38.2 SR16 likewise). The marked
      *> character-string has both. Another rule forbids it too: the
      *> precedence table gives the two symbols no order
      *> (§2023:13.18.40.6 Table 10), so no program breaks this rule
      *> alone. Fails if the program is accepted with no diagnostic at
      *> the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICEXV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-A PIC 99V.99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
