      *>--- conformance-case
      *> id: all-intrinsic-name-in-a-contained-program
      *> rules: [SR-12.3.8.3-13, 2014-SR-12.3.7.2-13,
      *>    2002-SR-12.2.7.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    all-intrinsic-name-in-a-contained-program-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR13: "If ALL is specified in the intrinsic
      *> format of the function-specifier, none of the names of the
      *> intrinsic functions may be specified as a user-defined word
      *> within the scope of this REPOSITORY paragraph." The contained
      *> program is in that scope, and its data item is named MAX.
      *> Fails if only the words of the program that has the paragraph
      *> are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AINCN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "AINCNS"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AINCNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  MAX PIC X.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "CONTAINED"
           EXIT PROGRAM.
       END PROGRAM AINCNS.
       END PROGRAM AINCN.
