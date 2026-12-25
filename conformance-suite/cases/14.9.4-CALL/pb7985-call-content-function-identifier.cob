      *>--- conformance-case
      *> id: pb7985-call-content-function-identifier
      *> rules: [SR-14.9.4.3-3, 2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3,
      *>    1985-SR-X.5.2.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb7985-call-content-function-identifier-ok
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB7985. "A function-identifier references a temporary
      *> data item" (§2023:8.4.3.2.4 GR1), which no section defines.
      *> "Identifier-2 shall reference an address-identifier or a data
      *> item defined in the file, working-storage, local-storage, or
      *> linkage section" (§2023:14.9.4.3 SR3, §2014:14.9.4.2 SR3;
      *> §2002:14.8.4.2 SR3 has the communication section too). The
      *> sentence has no BY phrase as its condition, and identifier-2
      *> is the BY CONTENT operand of the CALL that names no prototype.
      *> Expected: COBOL1677. The program-prototype CALL passes it as
      *> identifier-4 (pb7985_call_content_no_section_operands).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN.
<<         CALL "PB7985AS" USING BY CONTENT FUNCTION UPPER-CASE (X).
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7985AS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       SUB-PARA.
           DISPLAY L.
           EXIT PROGRAM.
       END PROGRAM PB7985AS.
       END PROGRAM PB7985A.
