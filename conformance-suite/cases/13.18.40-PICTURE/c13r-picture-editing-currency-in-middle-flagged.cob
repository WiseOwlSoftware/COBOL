      *>--- conformance-case
      *> id: c13r-picture-editing-currency-in-middle-flagged
      *> rules: [SR-13.18.40.3-26]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13r-picture-editing-legal
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR26 "For extended editing sign control, the
      *> currency symbol when used shall be either the leftmost symbol in
      *> character-string-1, optionally preceded by character-1, or the
      *> rightmost symbol in character-string-1 optionally followed by
      *> character-1."
      *> The currency symbol of L9$9 is between two digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13REDCU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC 99T EDITING T IS ":".
       01  E2 PIC NNTNN EDITING T IS N":".
       01  E3 PIC XXTXX EDITING T IS ":".
       01  E4 PIC 99T EDITING T IS
           "::::::::::::::::::::::::::::::::::::::::::::::::::".
       01  E5 PIC 99T EDITING T IS ":".
       01  E6 PIC L999F EDITING L FOR NEGATIVE IS "-"
           EDITING F FOR POSITIVE IS "+".
       01  E7 PIC L999F EDITING L FOR NEGATIVE IS "("
           EDITING F FOR NEGATIVE IS ")".
       01  E8 PIC F999L EDITING F FOR NEGATIVE IS "("
           EDITING L FOR NEGATIVE IS ")".
<<     01  E9 PIC L9$9 EDITING L FOR NEGATIVE IS "(".
       01  E11 PIC 99T EDITING T IS N":" USAGE NATIONAL.
       01  E10 PIC 9999 USAGE PACKED-DECIMAL WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
