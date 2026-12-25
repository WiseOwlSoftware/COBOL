      *>--- conformance-case
      *> id: c13n2-value-alphanumeric-too-long
      *> rules: [1985-SR-VI.5.15.3-3, SR-13.18.63.3-4,
      *>    2014-SR-13.18.63.2-4, 2002-SR-13.16.61.2-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13n2-value-alphanumeric-too-long-ok
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR4: "Alphanumeric literals in the VALUE clause
      *> of an elementary item shall not exceed the size indicated by an
      *> explicit PICTURE clause." (§1985:VI.5.15.3: "Nonnumeric literals
      *> in a VALUE clause of an item must not exceed the size indicated by
      *> the PICTURE clause.")
      *> The literal has three characters and the item two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2F7880966.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 W PIC X(2) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
