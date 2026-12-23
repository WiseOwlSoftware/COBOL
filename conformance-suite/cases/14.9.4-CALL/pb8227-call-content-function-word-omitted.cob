      *>--- conformance-case
      *> id: pb8227-call-content-function-word-omitted
      *> rules: [SR-14.9.4.3-3, 2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8227. The REPOSITORY paragraph names REVERSE as an
      *> intrinsic function, so REVERSE (X) without the word FUNCTION is
      *> a function-identifier (§2023:8.4.3.2.3 SR2) and "references a
      *> temporary data item" (§2023:8.4.3.2.4 GR1). "Identifier-2 shall
      *> reference an address-identifier or a data item defined in the
      *> file, working-storage, local-storage, or linkage section"
      *> (§2023:14.9.4.3 SR3, §2014:14.9.4.2 SR3; §2002:14.8.4.2 SR3 has
      *> the communication section too). Expected: COBOL1677. The
      *> program-prototype CALL passes it
      *> (pb8227_call_prototype_function_spellings).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8227B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION REVERSE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB8227BS" USING BY CONTENT REVERSE (X).
           STOP RUN.
