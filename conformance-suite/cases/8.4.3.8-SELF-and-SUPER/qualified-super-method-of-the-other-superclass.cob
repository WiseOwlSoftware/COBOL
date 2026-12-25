      *>--- conformance-case
      *> id: qualified-super-method-of-the-other-superclass
      *> rules: [2002-GR-8.4.2.8.3-4, 2014-GR-8.4.2.8.3-4,
      *>    GR-8.4.3.8.4-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.10, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.8.4 GR4 (§2002:8.4.2.8.3 GR4, §2014:8.4.2.8.3
      *> GR4): "If object-class-name-1 is specified, the search for the
      *> method shall include only those methods defined for
      *> object-class-name-1."
      *> MB is a method of QSOTHB, a class that QSOTHC inherits, so
      *> INVOKE may name it (§2023:14.9.23.3 SR4i). The search covers
      *> the methods of QSOTHA alone, does not find it, and the
      *> EC-OO-METHOD exception condition is set to exist
      *> (§2023:14.9.23.4 GR7b). With QSOTHB OF SUPER the same method
      *> is found. Fails if the search goes on to the other
      *> superclasses.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QSOTHM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS QSOTHC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE QSOTHC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE QSOTHC "NEW" RETURNING O
           INVOKE O "GO-IT"
           STOP RUN.
       END PROGRAM QSOTHM.
       IDENTIFICATION DIVISION.
       CLASS-ID. QSOTHA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "RAN-MA".
       END METHOD MA.
       END OBJECT.
       END CLASS QSOTHA.
       IDENTIFICATION DIVISION.
       CLASS-ID. QSOTHB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "RAN-MB".
       END METHOD MB.
       END OBJECT.
       END CLASS QSOTHB.
       IDENTIFICATION DIVISION.
       CLASS-ID. QSOTHC INHERITS FROM QSOTHA QSOTHB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS QSOTHA
           CLASS QSOTHB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GO-IT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "NOT FOUND"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE QSOTHB OF SUPER "MB"
           INVOKE QSOTHA OF SUPER "MB"
           DISPLAY "END".
       END METHOD GO-IT.
       END OBJECT.
       END CLASS QSOTHC.
