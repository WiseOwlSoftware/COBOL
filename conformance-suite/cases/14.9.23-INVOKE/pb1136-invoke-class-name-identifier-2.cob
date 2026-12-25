*>--- conformance-case
*> id: pb1136-invoke-class-name-identifier-2
*> rules: [SR-14.9.23.3-3, SR-14.9.23.3-7, 2014-SR-14.9.22.2-7,
*>    2014-SR-14.9.22.2-3, 2002-SR-14.8.22.2-3, 2002-SR-14.8.22.2-7]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1136-invoke-class-name-identifier-2-control
*>---
      *> ISO §2023:14.9.23.3 SR3: "If object-class-name-1 is specified, literal-1
      *> shall be specified."  (SR7: "Identifier-2 may be specified only when
      *> identifier-1 is a universal object reference.")  PB1136C2 is a
      *> class-name, so the method name held in MA is refused under SR3 -
      *> the compile used to resolve PB1136C2 as a data item first and print
      *> the resolver's false "'PB1136C2' is not defined".  kb/Work PB1136.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1136C2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MA PIC X(5) VALUE "GREET".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1136C2 MA.  *> <<
           STOP RUN.
       END PROGRAM PB1136N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1136C2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HI".
       END METHOD GREET.
       END FACTORY.
       END CLASS PB1136C2.
