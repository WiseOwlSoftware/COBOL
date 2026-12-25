      *>--- conformance-case
      *> id: s14-active-class-argument
      *> rules: [2002-SR-14.7.1.2.2-1, 2014-SR-14.8.1.2.2-1,
      *>    GR-14.8.2.3.3-1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the declared types and the INVOKE show it"}
      *> control: s14-active-class-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3 (ACTIVE-CLASS formal, condition 1): on the
      *> marked line SET of the argument Q into an ACTIVE-CLASS
      *> reference is not valid. Condition 2 fails too: no class-name
      *> or ONLY reference invokes.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14ASC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "M".
           GOBACK.
       END METHOD M.
       IDENTIFICATION DIVISION.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 AF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 Q USAGE OBJECT REFERENCE S14ASC.
       PROCEDURE DIVISION.
           SET A TO SELF
           SET Q TO SELF
           SET AF TO NULL
<<         INVOKE SELF "M" USING BY CONTENT Q
           GOBACK.
       END METHOD N.
       END OBJECT.
       END CLASS S14ASC.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14ASS INHERITS FROM S14ASC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14ASC.
       END CLASS S14ASS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ASM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14ASC
           CLASS S14ASS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE S14ASC ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE S14ASC "NEW" RETURNING R
           INVOKE R "N"
           STOP RUN.
       END PROGRAM S14ASM.
