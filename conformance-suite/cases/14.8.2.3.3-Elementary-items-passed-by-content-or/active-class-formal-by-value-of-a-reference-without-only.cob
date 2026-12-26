      *>--- conformance-case
      *> id: active-class-formal-by-value-of-a-reference-without-only
      *> rules: [2002-SR-14.7.1.2.2-2, 2014-SR-14.8.1.2.2-2,
      *>    GR-14.8.2.3.3-2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the declared types and the INVOKE show it"}
      *> control: active-class-formal-by-value-of-a-reference-without-only-control
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.3 (elementary items passed by content or by
      *> value; the formal parameter is described with the ACTIVE-CLASS
      *> phrase), condition 2: the method is invoked with a reference
      *> described with the class-name and ONLY, "and a SET statement
      *> shall be valid in the activating unit with the argument as the
      *> sending operand and an object reference described with that
      *> object-class-name and the ONLY phrase" as the receiving
      *> operand. X, passed by value, is described without ONLY, so
      *> that SET is not valid. Condition 1 fails too: neither SELF nor
      *> SUPER nor an ACTIVE-CLASS reference invokes. Fails if the
      *> conditions are looked at for an argument by content only.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3P7OK INHERITS FROM BASE.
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
       END OBJECT.
       END CLASS D3P7OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7OM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D3P7OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE D3P7OK ONLY.
       01 X USAGE OBJECT REFERENCE D3P7OK.
       01 AO USAGE OBJECT REFERENCE D3P7OK ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE D3P7OK "NEW" RETURNING R
           SET X TO R
           SET AO TO R
<<         INVOKE R "MV" USING BY VALUE X
           STOP RUN.
       END PROGRAM D3P7OM.
