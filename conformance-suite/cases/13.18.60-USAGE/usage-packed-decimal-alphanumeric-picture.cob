      *>--- conformance-case
      *> id: usage-packed-decimal-alphanumeric-picture
      *> rules: [SR-13.18.60.3-3, 2014-SR-13.18.60.2-3,
      *>    2002-SR-13.16.58.2-3, 1985-SR-VI.5.14.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: usage_packed_decimal_numeric_picture
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR3: "An elementary data item whose
      *> declaration contains, or an elementary data item subordinate
      *> to a group item whose declaration contains, a USAGE clause
      *> specifying BINARY, COMPUTATIONAL, or PACKED-DECIMAL shall be
      *> specified only with a picture character-string that describes
      *> a numeric item."
      *> The entry of a packed-decimal item has an alphanumeric
      *> PICTURE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N008.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 WS-ITEM PIC X(4) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
