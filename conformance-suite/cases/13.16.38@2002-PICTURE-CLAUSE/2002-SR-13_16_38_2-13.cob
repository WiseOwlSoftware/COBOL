      *>--- conformance-case
      *> id: 2002-SR-13_16_38_2-13
      *> rules: [2002-SR-13.16.38.2-13, 2014-SR-13.18.40.2-14,
      *>    SR-13.18.40.3-17, 2002-SR-13.16.38.5-p2,
      *>    2014-SR-13.18.40.5-p2, SR-13.18.40.6-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture-symbols-mutually-exclusive-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR17: "The symbol 'P' and the symbol '.' are
      *> mutually exclusive in character-string-1" (§2014:13.18.40.2
      *> SR14 and §2002:13.16.38.2 SR13 likewise). The marked
      *> character-string has both, the 'P' in the rightmost digit
      *> position. Another rule forbids it too: the precedence table
      *> gives the two symbols no order (§2023:13.18.40.6 Table 10), so
      *> no program breaks this rule alone. Fails if the program is
      *> accepted with no diagnostic at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-A PIC 9.9P.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
