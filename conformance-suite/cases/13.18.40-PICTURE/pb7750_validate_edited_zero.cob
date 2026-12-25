      *>--- conformance-case
      *> id: pb7750_validate_edited_zero
      *> rules: [2002-GR-13.16.38.3-14, 2014-GR-13.18.40.3-14,
      *>    GR-13.18.40.4-15, 2002-GR-13.16.58.3-3, 2014-GR-13.18.60.3-3,
      *>    GR-13.18.60.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> implementor: determination D-VALIDATE-EDITED-ZERO (kb/Work
      *> PB7750): the edit of zero that MOVE ZERO stores passes format
      *> validation.
      *> §2023:13.18.60.4 GR3 (§2014:13.18.60.3 GR3, §2002:13.16.58.3
      *> GR3): the VALIDATE statement may check that a content is
      *> compatible with the PICTURE clause; "Rules for compatibility are
      *> implementor-defined." The rule of the PICTURE clause
      *> (§2023:13.18.40.4 GR15) has the period position "checked to
      *> contain the character period" with no exception for a zero, and
      *> the editing rules give that zero no period in ZZ.ZZ: a compiler
      *> may report it invalid. So the test is not in a portable suite.
      *> The same for a comma item, for * (a digit is asked for right
      *> after the point) and for the floating symbols.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7750.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N1 PIC ZZ.ZZ.
           05  N2 PIC Z,ZZZ.ZZ.
           05  N3 PIC **.**.
           05  N4 PIC $$.$$.
           05  N5 PIC --.--.
       01  ST.
           05  S1 PIC X
               VALIDATE-STATUS "E" WHEN ERROR FOR N1
               VALIDATE-STATUS "K" WHEN NO ERROR FOR N1.
           05  S2 PIC X
               VALIDATE-STATUS "E" WHEN ERROR FOR N2
               VALIDATE-STATUS "K" WHEN NO ERROR FOR N2.
           05  S3 PIC X
               VALIDATE-STATUS "E" WHEN ERROR FOR N3
               VALIDATE-STATUS "K" WHEN NO ERROR FOR N3.
           05  S4 PIC X
               VALIDATE-STATUS "E" WHEN ERROR FOR N4
               VALIDATE-STATUS "K" WHEN NO ERROR FOR N4.
           05  S5 PIC X
               VALIDATE-STATUS "E" WHEN ERROR FOR N5
               VALIDATE-STATUS "K" WHEN NO ERROR FOR N5.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ZERO TO N1 N2 N3 N4 N5
           VALIDATE G
           DISPLAY "ZERO " ST
           STOP RUN.
