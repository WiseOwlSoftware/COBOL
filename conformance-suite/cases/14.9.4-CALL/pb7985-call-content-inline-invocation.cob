      *>--- conformance-case
      *> id: pb7985-call-content-inline-invocation
      *> rules: [SR-14.9.4.3-3, 2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7985. An inline method invocation references the
      *> temporary data item that holds the value the method returns,
      *> which no section defines. "Identifier-2 shall reference an
      *> address-identifier or a data item defined in the file,
      *> working-storage, local-storage, or linkage section"
      *> (§2023:14.9.4.3 SR3, §2014:14.9.4.2 SR3; §2002:14.8.4.2 SR3
      *> has the communication section too). The sentence has no BY
      *> phrase as its condition, and identifier-2 is the BY CONTENT
      *> operand of the CALL that names no prototype. Expected:
      *> COBOL1677. The program-prototype CALL passes it as
      *> identifier-4 (pb7985_call_content_no_section_operands).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7985EK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB7985EK.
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
       END CLASS PB7985EK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7985EK
           PROPERTY PP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB7985EK.
       01 X PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB7985EK "NEW" RETURNING O.
           CALL "PB7985ES" USING BY CONTENT O :: "GET4".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985ES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       SUB-PARA.
           DISPLAY L.
           EXIT PROGRAM.
       END PROGRAM PB7985ES.
       END PROGRAM PB7985E.
