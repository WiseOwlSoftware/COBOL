      *>--- conformance-case
      *> id: interface_methods_of_one_name_with_different_parameters
      *> rules: [SR-8.4.6.5-p3, 2014-SR-8.4.5.4-p3]
      *> accept: {from: 2014}
      *> requires: [A.3-45, A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.5 p3 (§2014:8.4.5.4 p3): "The methods declared in an
      *> interface definition shall have unique method resolution
      *> signatures within that interface definition." The signature holds
      *> a description of each parameter (§2023:9.3.5.3, §2014:9.3.5.2),
      *> so the two methods SHOW of the interface are unique: one has a
      *> numeric parameter, the other an alphanumeric one.
      *> Each argument has the description of the formal parameter of one
      *> method alone, which is the one invoked through the object
      *> reference of the interface.
      *> Fails if a compiler asks for unique method-names in an interface,
      *> as COBOL 2002 does.
      *> Two methods of one name are parametric polymorphism, which is
      *> optional (§2023:A.4.10 item 3, §2014:A.4.9 item 3), and the
      *> algorithm of the resolution is processor-dependent (§2023:A.3
      *> item 45, §2014:A.3 item 39).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. SIGIFC.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 9(4).
       PROCEDURE DIVISION USING P.
       END METHOD SHOW.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
       END METHOD SHOW.
       END INTERFACE SIGIFC.
       IDENTIFICATION DIVISION.
       CLASS-ID. SIGCLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE SIGIFC.
       OBJECT. IMPLEMENTS SIGIFC.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 9(4).
       PROCEDURE DIVISION USING P.
       SHOW-P.
           DISPLAY "NUMERIC".
       END METHOD SHOW.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
       SHOW-P.
           DISPLAY "ALPHANUMERIC".
       END METHOD SHOW.
       END OBJECT.
       END CLASS SIGCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGIFCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SIGCLS
           INTERFACE SIGIFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE SIGCLS.
       01  I USAGE OBJECT REFERENCE SIGIFC.
       01  N PIC 9(4) VALUE 1234.
       01  X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SIGCLS "NEW" RETURNING O
           SET I TO O
           INVOKE I "SHOW" USING X
           INVOKE I "SHOW" USING N
           STOP RUN.
       END PROGRAM SIGIFCM.
