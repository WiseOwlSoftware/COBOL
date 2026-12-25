      *>--- conformance-case
      *> id: c13r-picture-editing-usage-national-alphanumeric-literal-flagged
      *> rules: [SR-13.18.40.3-9]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13r-picture-editing-legal
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR9 "If USAGE IS NATIONAL is specified for the
      *> subject of the entry or if character-string-1 contains the
      *> symbol 'N', literal-1, literal-2, and literal-3 shall be
      *> national literals. Otherwise, literal-1, literal-2, and
      *> literal-3 shall be alphanumeric literals. The total number of
      *> characters in literal-1, literal-2, or literal-3 shall not
      *> exceed 50."
      *> USAGE NATIONAL is specified, the picture string has no N, and
      *> literal-1 is an alphanumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13REDNU.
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
       01  E9 PIC L$99 EDITING L FOR NEGATIVE IS "(".
<<     01  E11 PIC 99T EDITING T IS ":" USAGE NATIONAL.
       01  E10 PIC 9999 USAGE PACKED-DECIMAL WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
