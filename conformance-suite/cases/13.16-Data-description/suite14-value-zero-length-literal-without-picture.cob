      *>--- conformance-case
      *> id: suite14-value-zero-length-literal-without-picture
      *> rules: [2014-SR-13.16.2-9, SR-13.16.3-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_value_literal_without_picture
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR9 (§2023:13.16.3 SR9): "The PICTURE clause
      *> may be omitted for an elementary item when an
      *> alphanumeric, boolean, or national literal that is not a
      *> zero-length literal is specified in the data-item format
      *> of the VALUE clause." The literal of W has length zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W VALUE "".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
