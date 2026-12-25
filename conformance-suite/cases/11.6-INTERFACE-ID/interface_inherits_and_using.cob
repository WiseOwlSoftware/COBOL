      *>--- conformance-case
      *> id: interface_inherits_and_using
      *> rules: [2002-FMT-11.5.1, 2014-FMT-11.6.1, FMT-11.6.2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.6.2 (§2014:11.6.1, §2002:11.5.1): one INTERFACE-ID
      *> paragraph has the INHERITS phrase and the USING phrase. IUHB
      *> inherits MA from IUHA and has a method MB of its own, whose
      *> parameter is an object of the parameter-name T. The expansion
      *> IUHX of IUHB takes the class IUHE for T, and a class
      *> implements IUHX, so both methods are invoked through it. Fails
      *> if the two phrases are alternatives, or if USING or T is read
      *> as one more interface-name of the INHERITS phrase.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IUHA.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE IUHA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IUHB INHERITS FROM IUHA USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IUHA
           CLASS T.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING A.
       END METHOD MB.
       END INTERFACE IUHB.
       IDENTIFICATION DIVISION.
       CLASS-ID. IUHE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ME.
       PROCEDURE DIVISION.
           DISPLAY "E".
       END METHOD ME.
       END OBJECT.
       END CLASS IUHE.
       IDENTIFICATION DIVISION.
       CLASS-ID. IUHC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS IUHE
           INTERFACE IUHB
           INTERFACE IUHX EXPANDS IUHB USING IUHE.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IUHX.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "I1".
       END METHOD MA.
       METHOD-ID. MB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A USAGE OBJECT REFERENCE IUHE.
       PROCEDURE DIVISION USING A.
           DISPLAY "I2"
           INVOKE A "ME".
       END METHOD MB.
       END OBJECT.
       END CLASS IUHC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IUHP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IUHC
           CLASS IUHE
           INTERFACE IUHB
           INTERFACE IUHX EXPANDS IUHB USING IUHE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IUHX.
       01 E USAGE OBJECT REFERENCE IUHE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE IUHE "NEW" RETURNING E
           INVOKE IUHC "NEW" RETURNING O
           INVOKE O "MA"
           INVOKE O "MB" USING E
           STOP RUN.
       END PROGRAM IUHP.
