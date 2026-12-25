      *>--- conformance-case
      *> id: l1c06_entry_convention_oo
      *> rules: [GR-8.3.2.2-L4.2, GR-11.9.7.4-2, 2014-GR-11.9.6.3-4,
      *>    2014-GR-11.9.6.3-2, 2014-SR-11.9.6.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.9.7.4 GR2 (§2014:11.9.6.3 GR2): "When COBOL is
      *> specified, the naming convention and mapping of method-names and
      *> program-names are as specified in 8.3.2.2, User-defined words".
      *> There a method-name of the COBOL convention is a COBOL word, in
      *> which a small letter and the capital one are the same. So the
      *> literals "sayhi", "SAYHI" and "ping" reach the methods SayHi and
      *> Ping of a class and of an interface whose clause is
      *> ENTRY-CONVENTION IS COBOL.
      *> L1C06JD and L1C06JIB have no clause; each inherits the
      *> convention of the first class or interface that it names (GR4 a,
      *> b), here COBOL too.
      *> Fails if a method-name is matched letter by letter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06J.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C06JB
           CLASS L1C06JD
           CLASS L1C06JC
           INTERFACE L1C06JIB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE L1C06JB.
       01 OD USAGE OBJECT REFERENCE L1C06JD.
       01 OI USAGE OBJECT REFERENCE L1C06JIB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE L1C06JB "NEW" RETURNING OB.
           INVOKE OB "sayhi".
           INVOKE L1C06JD "NEW" RETURNING OD.
           INVOKE OD "SAYHI".
           INVOKE OD "extra".
           INVOKE L1C06JC "NEW" RETURNING OI.
           INVOKE OI "ping".
           DISPLAY "MAIN-END".
           STOP RUN.
       END PROGRAM L1C06J.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C06JB INHERITS FROM BASE.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SayHi.
       PROCEDURE DIVISION.
           DISPLAY "BASE-HI".
       END METHOD SayHi.
       END OBJECT.
       END CLASS L1C06JB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C06JD INHERITS FROM L1C06JB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C06JB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. Extra.
       PROCEDURE DIVISION.
           DISPLAY "DER-EXTRA".
       END METHOD Extra.
       END OBJECT.
       END CLASS L1C06JD.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C06JIA.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       PROCEDURE DIVISION.
       METHOD-ID. Ping.
       PROCEDURE DIVISION.
       END METHOD Ping.
       END INTERFACE L1C06JIA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C06JIB INHERITS FROM L1C06JIA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C06JIA.
       PROCEDURE DIVISION.
       END INTERFACE L1C06JIB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C06JC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE L1C06JIB.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C06JIB.
       PROCEDURE DIVISION.
       METHOD-ID. Ping.
       PROCEDURE DIVISION.
           DISPLAY "IF-PING".
       END METHOD Ping.
       END OBJECT.
       END CLASS L1C06JC.
