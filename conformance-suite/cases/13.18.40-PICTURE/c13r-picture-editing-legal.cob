      *>--- conformance-case
      *> id: c13r-picture-editing-legal
      *> rules: [SR-13.18.40.3-8, SR-13.18.40.3-9, SR-13.18.40.3-10,
      *>     SR-13.18.40.3-11, SR-13.18.40.3-24, SR-13.18.40.3-25,
      *>     SR-13.18.40.3-26, SR-13.18.40.3-31]
      *> accept: {from: 2023}
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the PICTURE syntax rules of the
      *> EDITING phrase and of NO SIGN whose violations are the flagged
      *> tests c13r-picture-editing-*: each of those is this program with
      *> one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13REDL.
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
       01  E11 PIC 99T EDITING T IS N":" USAGE NATIONAL.
       01  E10 PIC 9999 USAGE PACKED-DECIMAL WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
