      *>--- conformance-case
      *> id: picture-editing-second-phrase-character-absent
      *> rules: [SR-13.18.40.3-10]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13r-picture-editing-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR10: "If the EDITING phrase is specified,
      *> the character identified by character-1 shall appear at least
      *> once in character-string-1." L of the first EDITING phrase
      *> appears in L999, F of the second one does not. Fails if the
      *> first EDITING phrase alone is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICED2A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC 99T EDITING T IS ":".
<<     01  E6 PIC L999 EDITING L FOR NEGATIVE IS "-"
           EDITING F FOR POSITIVE IS "+".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
