      *>--- conformance-case
      *> id: picture-editing-for-in-an-alphanumeric-item
      *> rules: [SR-13.18.40.3-12]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: picture-editing-for-in-an-alphanumeric-item-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR12: "If the FOR phrase is specified,
      *> character-1 is an extended editing sign control symbol,
      *> character-1 is limited to numeric or numeric-edited data
      *> items". The other symbols of the character-string are X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFORX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC XXL EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
