      *>--- conformance-case
      *> id: picture-editing-for-beside-an-asterisk
      *> rules: [SR-13.18.40.3-12]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: picture-editing-for-beside-an-asterisk-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR12 b): if the FOR phrase is specified,
      *> "Character-string-1 shall contain character-1 and only the
      *> symbols '9', '.', the currency symbol, 'P', 'V', or 'Z'." The
      *> list has the suppression symbol 'Z' and not the other one,
      *> '*'. Fails if '*' is taken wherever 'Z' is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICFORAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC **9L EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
