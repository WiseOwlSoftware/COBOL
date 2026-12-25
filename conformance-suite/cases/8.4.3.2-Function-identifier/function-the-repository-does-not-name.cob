      *>--- conformance-case
      *> id: function-the-repository-does-not-name
      *> rules: [SR-8.4.3.2.3-2, 2014-SR-8.4.2.2.2-2,
      *>    2002-SR-8.4.2.2.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: function-the-repository-does-not-name-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR2 (§2014:8.4.2.2.2 SR2, §2002:8.4.2.2.2 SR2):
      *> the word FUNCTION may be omitted "If intrinsic-function-name-1
      *> or the ALL phrase is specified in the REPOSITORY paragraph";
      *> "otherwise the word FUNCTION is required". The paragraph names
      *> UPPER-CASE. It does not name LOWER-CASE, so that function needs
      *> the word.
      *> Fails if one intrinsic function in the paragraph frees them
      *> all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNONAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UPPER-CASE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE UPPER-CASE ("ab") TO W.
           DISPLAY W.
<<         MOVE LOWER-CASE ("CD") TO W.
           DISPLAY W.
           STOP RUN.
