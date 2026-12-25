      *>--- conformance-case
      *> id: expands_in_and_outside_the_repository_paragraph
      *> rules: [2002-SR-8.10-T1.16, 2014-SR-8.10-T1.20, SR-8.10-T1.27]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:8.10 (§2002:8.10, §2014:8.10): "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
      *> EXPANDS is a keyword in the class-specifier and in the
      *> interface-specifier of the REPOSITORY paragraph, and the name
      *> of a data item in the same program. The class C8EXKB is the
      *> class C8EXKP with the class BASE for its parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. C8EXKP INHERITS FROM BASE USING PARM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PARM.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYIT.
       PROCEDURE DIVISION.
           DISPLAY "EXPANDED".
       END METHOD SAYIT.
       END FACTORY.
       END CLASS C8EXKP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C8EXFP USING PARM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARM.
       PROCEDURE DIVISION.
       END INTERFACE C8EXFP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8EXPW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS C8EXKP
           INTERFACE C8EXFP
           CLASS C8EXKB EXPANDS C8EXKP USING BASE
           INTERFACE C8EXFB EXPANDS C8EXFP USING BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXPANDS PIC X(4) VALUE "NAME".
       01  R USAGE OBJECT REFERENCE C8EXFB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C8EXKB "SAYIT"
           SET R TO NULL
           IF R = NULL DISPLAY EXPANDS END-IF
           STOP RUN.
       END PROGRAM C8EXPW.
