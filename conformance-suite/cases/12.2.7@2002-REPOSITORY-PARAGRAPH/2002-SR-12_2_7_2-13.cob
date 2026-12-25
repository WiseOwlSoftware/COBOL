      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-13
      *> rules: [2002-SR-12.2.7.2-13, 2014-SR-12.3.7.2-13,
      *>    SR-12.3.8.3-13, SR-8.3.2.1-5, 2014-SR-8.3.1.1-5,
      *>    2002-SR-8.3.1.1-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-12_2_7_2-13-control
      *> source-format: fixed
      *>---
      *> §2002:12.2.7.2 SR13: "If ALL is specified in the intrinsic
      *> format of the function-specifier, none of the names of the
      *> intrinsic functions may be specified as a user-defined word
      *> within the scope of this REPOSITORY paragraph" (§2014:12.3.7.2
      *> SR13 and §2023:12.3.8.3 SR13 likewise). MAX is the name of an
      *> intrinsic function of the three editions and in none of them a
      *> reserved word, so only this rule forbids the data-name. Fails
      *> if the program is accepted with no diagnostic at the marked
      *> entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLINTF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 MAX PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
