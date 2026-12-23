      *>--- conformance-case
      *> id: 2014-GR-14_6_2_2-p2
      *> rules: [2014-GR-14.6.2.2-p2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.2.2 p2 (State of a function, method, object, or
      *> program). An output test: the program must translate and run at
      *> 2014 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by
      *> inventory-2014 r32 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NQ.
       SPECIAL-NAMES.
           ALPHABET NQ FOR NATIONAL IS N"Q" N"Z".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-LOW PIC N VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWF.
       PROCEDURE DIVISION.
           IF F-LOW = N"Q" DISPLAY "FAC Q"
           ELSE DISPLAY "FAC OTHER" END-IF
           EXIT METHOD.
       END METHOD SHOWF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O-LOW PIC N VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       PROCEDURE DIVISION.
           IF O-LOW = N"Q" DISPLAY "OBJ Q"
           ELSE DISPLAY "OBJ OTHER" END-IF
           EXIT METHOD.
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS DCC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS DCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE DCC.
       PROCEDURE DIVISION.
           INVOKE DCC "NEW" RETURNING R
           INVOKE R "SHOWIT"
           INVOKE DCC "SHOWF"
           STOP RUN.
       END PROGRAM DCMAIN.
