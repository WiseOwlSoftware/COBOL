      *>--- conformance-case
      *> id: string-into-an-alphanumeric-edited-item
      *> rules: [1985-SR-VI.6.25.3-4]
      *> flag: {kind: syntax, at: [85]}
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
       01  AE PIC XXBXX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO AE.
<<         STRING "AB" DELIMITED BY SIZE INTO AE.
           DISPLAY AE.
           STOP RUN.
