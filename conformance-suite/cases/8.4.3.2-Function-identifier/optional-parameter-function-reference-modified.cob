      *>--- conformance-case
      *> id: optional-parameter-function-reference-modified
      *> rules: [SR-8.4.3.2.3-6, 2014-SR-8.4.2.2.2-6,
      *>    2002-SR-8.4.2.2.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: optional-parameter-function-reference-modified-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR6 (§2014:8.4.2.2.2 SR6, §2002:8.4.2.2.2 SR4):
      *> "If a function's definition permits arguments and a left
      *> parenthesis immediately follows function-prototype-name-1 or
      *> intrinsic-function-name-1, the left parenthesis is always
      *> treated as the left parenthesis of that function's arguments."
      *> The parameter of OPTFRMF is optional, so the function may be
      *> referenced without arguments; the colon does not make the
      *> parenthesis that of a reference modifier, and 1:4 is no
      *> argument.
      *> Fails if a compiler decides by the colon. The control writes
      *> the empty list of arguments first.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OPTFRMF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(8).
       01 R PIC X(8).
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
           IF A IS OMITTED
               MOVE "abcdefgh" TO R
           ELSE
               MOVE A TO R
           END-IF.
           GOBACK.
       END FUNCTION OPTFRMF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTFRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OPTFRMF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION OPTFRMF (1:4) TO T4.
           DISPLAY T4.
           STOP RUN.
       END PROGRAM OPTFRM.
