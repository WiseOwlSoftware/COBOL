      *>--- conformance-case
      *> id: picture-editing-for-beside-a-plus
      *> rules: [SR-13.18.40.3-12]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: picture-editing-for-beside-a-plus-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR12: if the FOR phrase is specified, "No
      *> editing sign control symbols may be specified in
      *> character-string-1." The character-string has the symbol +
      *> beside character-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFORPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC +99L EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
