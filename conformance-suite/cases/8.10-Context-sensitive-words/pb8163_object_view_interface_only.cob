      *>--- conformance-case
      *> id: pb8163_object_view_interface_only
      *> rules: [SR-8.10-T3.2, 2002-SR-8.10-T1.38, 2014-SR-8.10-T1.50]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8163 - the object-view prints ONLY after
      *> object-class-name-1 and not after interface-name-1, so after
      *> an interface-name the word is the data item ONLY, the second
      *> argument.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8163A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB8163AC
           INTERFACE PB8163AI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O-1 USAGE OBJECT REFERENCE PB8163AC.
       01  O-X USAGE OBJECT REFERENCE.
       01  ONLY PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB8163AC "NEW" RETURNING O-1
           SET O-X TO O-1
           INVOKE O-1 "SHOW" USING O-X AS PB8163AI
               ONLY
           STOP RUN.
       END PROGRAM PB8163A.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB8163AI.
       PROCEDURE DIVISION.
       END INTERFACE PB8163AI.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB8163AC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB8163AI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB8163AI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P-1 USAGE OBJECT REFERENCE PB8163AI.
       01  P-2 PIC X.
       PROCEDURE DIVISION USING P-1 P-2.
       SHOW-P.
           DISPLAY "[" P-2 "]".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB8163AC.
