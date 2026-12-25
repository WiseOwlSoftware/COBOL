      *>--- conformance-case
      *> id: c13r-picture-editing-character-absent-flagged
      *> rules: [SR-13.18.40.3-10]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13r-picture-editing-legal
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR10 "If the EDITING phrase is specified, the
      *> character identified by character-1 shall appear at least once
      *> in character-string-1."
      *> T does not appear in 9999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13REDAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC 99T EDITING T IS ":".
       01  E2 PIC NNTNN EDITING T IS N":".
       01  E3 PIC XXTXX EDITING T IS ":".
       01  E4 PIC 99T EDITING T IS
           "::::::::::::::::::::::::::::::::::::::::::::::::::".
<<     01  E5 PIC 9999 EDITING T IS ":".
       01  E6 PIC L999F EDITING L FOR NEGATIVE IS "-"
           EDITING F FOR POSITIVE IS "+".
       01  E7 PIC L999F EDITING L FOR NEGATIVE IS "("
           EDITING F FOR NEGATIVE IS ")".
       01  E8 PIC F999L EDITING F FOR NEGATIVE IS "("
           EDITING L FOR NEGATIVE IS ")".
       01  E9 PIC L$99 EDITING L FOR NEGATIVE IS "(".
       01  E11 PIC 99T EDITING T IS N":" USAGE NATIONAL.
       01  E10 PIC 9999 USAGE PACKED-DECIMAL WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
