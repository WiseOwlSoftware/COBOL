      *>--- conformance-case
      *> id: c13r-picture-editing-extended-letter-flagged
      *> rules: [SR-13.18.40.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: c13r-picture-editing-legal
      *> requires: [A.3-23, A.4.6]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR8 "Character-1 shall be any basic letter in
      *> the COBOL character set except those specified in a
      *> CURRENCY-SIGN clause or a basic letter character A, B, C, D, E,
      *> N, P, R, S, V, X, Z or their lowercase equivalents."
      *> Character-1 is É, which is no basic letter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13REDNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E1 PIC 99É EDITING É IS ":".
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
       01  E11 PIC 99T EDITING T IS N":" USAGE NATIONAL.
       01  E10 PIC 9999 USAGE PACKED-DECIMAL WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
