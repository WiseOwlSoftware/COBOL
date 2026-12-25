      *>--- conformance-case
      *> id: string-into-an-alphanumeric-edited-item
      *> rules: [1985-SR-VI.6.25.3-4, 2002-SR-14.8.39.2-4,
      *>    2014-SR-14.9.39.2-5, SR-14.9.43.3-5]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: string-into-an-alphanumeric-edited-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.25.3 SR4: "Identifier-3 must not represent an edited
      *> data item". AE is alphanumeric edited. Fails if only a numeric
      *> edited item is known as edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRAED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AE PIC XXBXX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         STRING "AB" DELIMITED BY SIZE INTO AE.
           DISPLAY AE.
           STOP RUN.
