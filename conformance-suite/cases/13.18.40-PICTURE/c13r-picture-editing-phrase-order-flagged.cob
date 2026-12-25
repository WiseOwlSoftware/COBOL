      *>--- conformance-case
      *> id: c13r-picture-editing-phrase-order-flagged
      *> rules: [SR-13.18.40.3-25]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13r-picture-editing-legal
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR25 "the first occurrence of the EDITING
      *> phrase shall be for the leftmost symbol in character-string-1
      *> and the second occurrence shall be for the rightmost symbol in
      *> character-string-1."
      *> The first EDITING phrase is for L, the rightmost symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13REDOR.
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
<<     01  E8 PIC F999L EDITING L FOR NEGATIVE IS ")"
           EDITING F FOR NEGATIVE IS "(".
       01  E9 PIC L$99 EDITING L FOR NEGATIVE IS "(".
       01  E11 PIC 99T EDITING T IS N":" USAGE NATIONAL.
       01  E10 PIC 9999 USAGE PACKED-DECIMAL WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
