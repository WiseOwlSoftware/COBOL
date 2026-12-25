      *>--- conformance-case
      *> id: suite02_national_low_value_of_the_sequence
      *> rules: [2002-GR-14.5.2.2-p2, 2002-GR-14.5.2.1.2.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.2 p2: "Before object data is placed in the initial
      *> state, the initial alphanumeric and national program collating
      *> sequences are determined"; §2002:14.5.2.1.2.1 p4 says the same of
      *> a program's data. The character with "the lowest ordinal position
      *> in the program collating sequence" is LOW-VALUE
      *> (§2002:12.2.6.3 GR9), so a national item with VALUE LOW-VALUE
      *> holds the first character of the national alphabet: Z in the
      *> object, Q in the program. The sequence of the machine, or that of
      *> the other unit, gives another character: the line would say OTHER.
       IDENTIFICATION DIVISION.
       CLASS-ID. S02NLVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NZQ.
       SPECIAL-NAMES.
           ALPHABET NZQ FOR NATIONAL IS N"Z" N"Q".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O-LOW PIC N USAGE NATIONAL VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
       M-1.
           EVALUATE TRUE
             WHEN O-LOW = N"Z" DISPLAY "OBJECT Z"
             WHEN OTHER DISPLAY "OBJECT OTHER"
           END-EVALUATE.
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS S02NLVC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02NLVM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NQZ.
       SPECIAL-NAMES.
           ALPHABET NQZ FOR NATIONAL IS N"Q" N"Z".
       REPOSITORY.
           CLASS S02NLVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S02NLVC.
       01 P-LOW PIC N USAGE NATIONAL VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE TRUE
             WHEN P-LOW = N"Q" DISPLAY "PROGRAM Q"
             WHEN OTHER DISPLAY "PROGRAM OTHER"
           END-EVALUATE
           INVOKE S02NLVC "NEW" RETURNING O
           INVOKE O "SHOW-IT"
           STOP RUN.
       END PROGRAM S02NLVM.
