      *>--- conformance-case
      *> id: 2014-SR-13_18_60_2-3
      *> rules: [SR-13.18.60.3-3, 2014-SR-13.18.60.2-3,
      *>    2002-SR-13.16.58.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_60_2-3-control
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2014:13.18.60.2 SR3 (§2002:13.16.58.2 SR3 and
      *> §2023:13.18.60.3 SR3 say the same): an item with USAGE BINARY
      *> "shall be specified only with a picture character-string that
      *> describes a numeric item."
      *> ZZ9 describes a numeric-edited item. Fails if a picture is
      *> taken as numeric because the item holds digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3BIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC ZZ9 USAGE BINARY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
