      *>--- conformance-case
      *> id: content-argument-without-factory-for-a-factory-formal
      *> rules: [2002-SR-14.7.1.2.2-1, 2014-SR-14.8.1.2.2-1,
      *>    GR-14.8.2.3.3-1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the declared types and the INVOKE show it"}
      *> control: s14-active-class-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3 condition 1 (§2014:14.8.1.2.2, §2002:14.7.1.2.2):
      *> the SET statement whose receiving operand is an ACTIVE-CLASS
      *> reference, "where the presence or absence of the FACTORY phrase is
      *> the same as in the formal parameter", is to be valid. The formal
      *> parameter is a FACTORY OF ACTIVE-CLASS reference, and the argument
      *> has not the FACTORY phrase, so the SET statement is not valid
      *> (§2023:14.9.39.3 SR14). Condition 2 does not hold either: no
      *> class-name or ONLY reference invokes. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. A26CIC INHERITS FROM BASE.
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
       METHOD-ID. MF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING P.
           DISPLAY "FACTORY FORMAL"
           GOBACK.
       END METHOD MF.
       IDENTIFICATION DIVISION.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 AF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 Q USAGE OBJECT REFERENCE A26CIC.
       PROCEDURE DIVISION.
           SET A TO SELF
           SET Q TO SELF
           SET AF TO NULL
           INVOKE SELF "M" USING BY CONTENT A
<<         INVOKE SELF "MF" USING BY CONTENT A
           GOBACK.
       END METHOD N.
       END OBJECT.
       END CLASS A26CIC.
       IDENTIFICATION DIVISION.
       CLASS-ID. A26CIS INHERITS FROM A26CIC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A26CIC.
       END CLASS A26CIS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26CIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS A26CIC
           CLASS A26CIS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE A26CIC ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE A26CIC "NEW" RETURNING R
           INVOKE R "N"
           STOP RUN.
       END PROGRAM A26CIM.
