      *>--- conformance-case
      *> id: suite14_validate_group_class
      *> rules: [GR-13.18.11.4-2, GR-13.18.11.4-3, GR-13.18.11.4-4,
      *>    2014-GR-13.18.11.3-2, 2014-GR-13.18.11.3-3,
      *>    2014-GR-13.18.11.3-4, 2002-GR-13.16.11.3-4,
      *>    2002-GR-13.16.11.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> The CLASS clause of a group is applied to each of its elementary
      *> items (§2014:13.18.11.3 GR4, §2023:13.18.11.4 GR4), to an item
      *> only if format validation found it valid (GR2). Every item is of
      *> usage display.
      *> 1 The items of G1 hold letters and spaces: nothing is raised. 2
      *> G1-Y holds a digit: content. 3 G2-N, PIC 9(2), holds a letter:
      *> format, and its class is not checked. 4 G2-X, PIC X, holds a
      *> letter: its format is valid and its content is not numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VGCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  G1        CLASS IS ALPHABETIC.
               10  G1-X  PIC X(2).
               10  G1-Y  PIC X(2).
           05  G2        CLASS IS NUMERIC.
               10  G2-X  PIC X.
               10  G2-N  PIC 9(2).
           05  G2W       REDEFINES G2 PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  FORMAT".
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  CONTENT".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1".
           MOVE "ABC " TO G1.
           VALIDATE G1.
           DISPLAY "2".
           MOVE "ABC1" TO G1.
           VALIDATE G1.
           DISPLAY "3".
           MOVE "1A2" TO G2W.
           VALIDATE G2.
           DISPLAY "4".
           MOVE "X12" TO G2W.
           VALIDATE G2.
           DISPLAY "END".
           STOP RUN.
