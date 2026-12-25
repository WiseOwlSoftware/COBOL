      *>--- conformance-case
      *> id: strong14-byref-active-class-legal
      *> rules: [2014-SR-14.8.1.2.1-4, 2002-SR-14.7.1.2.1-4,
      *>    GR-14.8.2.3.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2 rule 4: "If the formal parameter is described
      *> with the ACTIVE-CLASS phrase, one of the following conditions
      *> shall be true:" a) The argument is described with
      *> ACTIVE-CLASS, with the same presence of FACTORY, and the
      *> method is invoked with SELF, SUPER or an ACTIVE-CLASS
      *> reference; b) the argument is described with a class-name and
      *> ONLY, with the same presence of FACTORY, and the method is
      *> invoked with that class-name or a reference described with it
      *> and ONLY. (The 2002 and 2014 texts state the same.) A program
      *> invokes method M on a reference described with ONLY, passing
      *> an argument of the same class with ONLY: condition b). Method
      *> N invokes M on SELF, passing an ACTIVE-CLASS reference:
      *> condition a). Method MF has a formal parameter with FACTORY OF
      *> ACTIVE-CLASS and is invoked both ways with an argument that
      *> has the FACTORY phrase. The control of the flagged tests.
      *> Fails if an INVOKE is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ACM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14ACC
           CLASS S14ACZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S14ACC ONLY.
       01 X USAGE OBJECT REFERENCE S14ACC.
       01 AO USAGE OBJECT REFERENCE S14ACC ONLY.
       01 AP USAGE OBJECT REFERENCE S14ACC.
       01 AZ USAGE OBJECT REFERENCE S14ACZ ONLY.
       01 AF USAGE OBJECT REFERENCE FACTORY OF S14ACC ONLY.
       PROCEDURE DIVISION.
           INVOKE S14ACC "NEW" RETURNING R
           SET X TO R
           INVOKE R "M" USING AO
           DISPLAY "ACTIVE-CLASS"
           INVOKE R "MF" USING AF
           INVOKE R "N"
           GOBACK.
       END PROGRAM S14ACM.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14ACC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           GOBACK.
       END METHOD M.
       METHOD-ID. MF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "FACTORY".
       END METHOD MF.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 Y USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 YF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 Q USAGE OBJECT REFERENCE S14ACC.
       PROCEDURE DIVISION.
           SET Q TO SELF
           INVOKE SELF "M" USING Y
           DISPLAY "METHOD"
           INVOKE SELF "MF" USING YF.
       END METHOD N.
       END OBJECT.
       END CLASS S14ACC.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14ACZ.
       END CLASS S14ACZ.
