      *>--- conformance-case
      *> id: usage-binary-numeric-edited-picture
      *> rules: [SR-13.18.60.3-3, 2014-SR-13.18.60.2-3,
      *>    2002-SR-13.16.58.2-3, 1985-SR-VI.5.14.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: usage_binary_numeric_picture
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR3: an item with a USAGE clause "specifying
      *> BINARY, COMPUTATIONAL, or PACKED-DECIMAL shall be specified
      *> only with a picture character-string that describes a numeric
      *> item." §1985:VI.5.14.3 SR3 adds: "i.e., a PICTURE
      *> character-string that contains only the symbols 'P', 'S', 'V',
      *> and '9'." The PICTURE describes a numeric edited item.
      *> Fails if numeric edited is taken for numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N011.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-ITEM PIC ZZ9 USAGE BINARY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
