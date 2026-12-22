      *>--- conformance-case
      *> id: external_type_rules_2023
      *> rules: [GR-14.8.4.3-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.4.3: for external type declarations and their use
      *> the rules of 8 apply; here two declarations of one strong type
      *> agree. The DISPLAY lines of its .out are what the program
      *> requires.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34HSX3 IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       LINKAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC UU9.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
       END PROGRAM L1C34HSX3.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34HX3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM L1C34HSX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC $$9.
       01  A TYPE TC.
       PROCEDURE DIVISION.
           CALL L1C34HSX3 USING A.
           DISPLAY "A=[" A "]".
           STOP RUN.
       END PROGRAM L1C34HX3.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34HSX3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "$" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TC TYPEDEF STRONG.
           05  AMT         PIC UU9.
       LINKAGE SECTION.
       01  L TYPE TC.
       PROCEDURE DIVISION USING L.
           MOVE 42 TO AMT OF L.
           DISPLAY "L=[" L "]".
           GOBACK.
       END PROGRAM L1C34HSX3.
