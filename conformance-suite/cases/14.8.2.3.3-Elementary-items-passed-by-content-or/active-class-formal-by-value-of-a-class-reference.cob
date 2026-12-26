      *>--- conformance-case
      *> id: active-class-formal-by-value-of-a-class-reference
      *> rules: [2002-SR-14.7.1.2.2-1, 2014-SR-14.8.1.2.2-1,
      *>    GR-14.8.2.3.3-1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the declared types and the INVOKE show it"}
      *> control: active-class-formal-by-value-of-a-class-reference-control
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3 (elementary items passed by content or by
      *> value; the formal parameter is described with the ACTIVE-CLASS
      *> phrase), condition 1: "a SET statement shall be valid in the
      *> activating unit with the argument as the sending operand and
      *> an object reference described with the ACTIVE-CLASS phrase" as
      *> the receiving operand. SELF invokes the method, and Q, passed
      *> by value, is described with the class-name alone, so its
      *> object may be of a subclass and that SET is not valid.
      *> Condition 2 fails too: no class-name and no ONLY reference
      *> invokes. Fails if the conditions are looked at for an argument
      *> by content only.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3P7AK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING BY VALUE P.
           DISPLAY "MV"
           GOBACK.
       END METHOD MV.
       IDENTIFICATION DIVISION.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 Q USAGE OBJECT REFERENCE D3P7AK.
       PROCEDURE DIVISION.
           SET A TO SELF
           SET Q TO SELF
<<         INVOKE SELF "MV" USING BY VALUE Q
           GOBACK.
       END METHOD N.
       END OBJECT.
       END CLASS D3P7AK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7AM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D3P7AK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE D3P7AK ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE D3P7AK "NEW" RETURNING R
           INVOKE R "N"
           STOP RUN.
       END PROGRAM D3P7AM.
