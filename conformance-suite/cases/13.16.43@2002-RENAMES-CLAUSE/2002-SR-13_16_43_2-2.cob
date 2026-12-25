      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-2
      *> rules: [2002-SR-13.16.43.2-2, 2014-SR-13.18.45.2-2,
      *>    SR-13.18.45.3-2, 1985-SR-VI.5.11.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-13_16_43_2-2-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.43.2 SR2 (§2014:13.18.45.2 SR2, §2023:13.18.45.3
      *> SR2, §1985:VI.5.11.3 SR2): "All RENAMES entries referring to
      *> data items within a given record shall immediately follow
      *> the last data description entry of the associated record
      *> description entry." RN refers to items of REC1 and follows
      *> REC2.
      *> Fails if the compiler looks A1 and A2 up in every record
      *> above the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC1.
           05  A1 PIC XX VALUE "AB".
           05  A2 PIC XX VALUE "CD".
       01  REC2.
           05  B1 PIC XX VALUE "EF".
           05  B2 PIC XX VALUE "GH".
<<     66  RN RENAMES A1 THRU A2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY RN.
           STOP RUN.
