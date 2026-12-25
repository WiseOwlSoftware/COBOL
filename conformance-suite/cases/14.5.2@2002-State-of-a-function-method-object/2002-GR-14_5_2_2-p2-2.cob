      *>--- conformance-case
      *> id: 2002-GR-14_5_2_2-p2-2
      *> rules: [2002-GR-14.5.2.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.2 p2: the collating sequence is determined before
      *> object data is placed in the initial state, so VALUE LOW-VALUE
      *> in object data takes the class's sequence's lowest character
      *> (§2002:12.2.6.3 GR9), here "Z", in the data of the factory
      *> object (FACT) and in that of an instance object (OBJ). Fails
      *> if either is initialized with the native sequence.
       IDENTIFICATION DIVISION.
       CLASS-ID. CSOBJ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ZFIRST.
       SPECIAL-NAMES.
           ALPHABET ZFIRST IS "Z" "Q".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-LOW PIC X VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWF.
       PROCEDURE DIVISION.
           DISPLAY "FACT[" F-LOW "]"
           EXIT METHOD.
       END METHOD SHOWF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O-LOW PIC X VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       PROCEDURE DIVISION.
           DISPLAY "OBJ[" O-LOW "]"
           EXIT METHOD.
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS CSOBJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CSOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE CSOBJ.
       01 M-LOW PIC X VALUE LOW-VALUE.
       PROCEDURE DIVISION.
           INVOKE CSOBJ "SHOWF"
           INVOKE CSOBJ "NEW" RETURNING OREF
           INVOKE OREF "SHOWIT"
           IF M-LOW = "Z"
               DISPLAY "MAIN Z"
           ELSE
               DISPLAY "MAIN NOT Z"
           END-IF
           STOP RUN.
       END PROGRAM CSMAIN.
