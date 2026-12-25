      *>--- conformance-case
      *> id: picture-editing-for-beside-a-comma
      *> rules: [SR-13.18.40.3-12]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: picture-editing-for-beside-a-plus-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR12: if the FOR phrase is specified,
      *> "Character-string-1 shall contain character-1 and only the
      *> symbols '9', '.', the currency symbol, 'P', 'V', or 'Z'."
      *> The character-string has the insertion symbol comma beside
      *> character-1. A compiler that refuses only the editing sign
      *> control symbols there takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFORCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC L9,999 EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
