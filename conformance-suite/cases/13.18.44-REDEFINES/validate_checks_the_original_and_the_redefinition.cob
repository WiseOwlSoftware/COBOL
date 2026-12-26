      *>--- conformance-case
      *> id: validate_checks_the_original_and_the_redefinition
      *> rules: [GR-13.18.44.4-3, 2014-GR-13.18.44.3-3,
      *>    2002-GR-13.16.42.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.4 GR3: "each definition is used by the VALIDATE
      *> statement independently of the others, subjecting the same
      *> data locations to more than one set of checks"
      *> (§2014:13.18.44.3 GR3, §2002:13.16.42.3 GR3). F is two letters
      *> and FN redefines it as two digits. 12 is an error of F and not
      *> of FN, AB is an error of FN and not of F. M shows E for an
      *> item with an error and V for one without, F first. Fails if
      *> only one of the definitions is checked, or if the error of one
      *> is given to the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10VRED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  F PIC A(2).
           05  FN REDEFINES F PIC 9(2).
       01  M.
           05  M1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR F
                        VALIDATE-STATUS "V" WHEN NO ERROR FOR F.
           05  M2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR FN
                        VALIDATE-STATUS "V" WHEN NO ERROR FOR FN.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "12" TO R
           MOVE "**" TO M
           VALIDATE R
           DISPLAY "12 " M
           MOVE "AB" TO R
           MOVE "**" TO M
           VALIDATE R
           DISPLAY "AB " M
           STOP RUN.
