      *>--- conformance-case
      *> id: pb7985_call_content_no_section_operands
      *> rules: [SR-14.9.4.3-3, 2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7985, the accepting side of its refusals. The
      *> program-prototype CALL (AS NESTED) has identifier-4 BY
      *> CONTENT, which SR3 does not name: a function-identifier and an
      *> inline method invocation cross by value. In the CALL that
      *> names no prototype "Identifier-2 shall reference an
      *> address-identifier or a data item defined in the file,
      *> working-storage, local-storage, or linkage section"
      *> (§2023:14.9.4.3 SR3, §2014:14.9.4.2 SR3; §2002:14.8.4.2 SR3
      *> has the communication section too). The sentence has no BY
      *> phrase as its condition, and identifier-2 is the BY CONTENT
      *> operand of the CALL that names no prototype. An item of the
      *> working-storage section meets it. An object property "may be
      *> specified wherever a data item with that description would be
      *> valid as a sending item" (§2023:8.4.3.9.3 SR5), and does too.
      *> UPPER-CASE of abcd is ABCD, GET4 returns GET4, and PP holds
      *> PROP.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7985GK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB7985GK.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP PIC X(4) VALUE "PROP" PROPERTY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "GET4" TO R.
           GOBACK.
       END METHOD GET4.
       END OBJECT.
       END CLASS PB7985GK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7985GK
           PROPERTY PP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB7985GK.
       01 X PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB7985GK "NEW" RETURNING O.
           CALL "PB7985GS" AS NESTED
               USING BY CONTENT FUNCTION UPPER-CASE (X).
           CALL "PB7985GS" AS NESTED USING BY CONTENT O :: "GET4".
           CALL "PB7985GS" USING BY CONTENT X.
           CALL "PB7985GS" USING BY CONTENT PP OF O.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985GS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       SUB-PARA.
           DISPLAY L.
           EXIT PROGRAM.
       END PROGRAM PB7985GS.
       END PROGRAM PB7985G.
