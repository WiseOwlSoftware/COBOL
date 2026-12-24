      *>--- conformance-case
      *> id: suite14-content-argument-value-parameter
      *> rules: [GR-9.3.6-L3.4, 2014-GR-9.3.6-L3.4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "A syntax rule of
      *>    INVOKE asks of a typed invocation what this matching rule
      *>    asks"}
      *> control: suite14_content_argument_reference_parameter
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.2 SR5: "If a BY CONTENT or BY REFERENCE phrase is
      *> specified for an argument, a BY REFERENCE phrase shall be
      *> specified or implied for the corresponding formal parameter in
      *> the procedure division header."
      *> The argument is passed by content and the parameter is
      *> specified with the BY VALUE phrase, so no method matches;
      *> INVOKE requires the BY REFERENCE phrase.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1U2UM4BK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LE PIC Z9.
       LINKAGE SECTION.
       01 L PIC 9.
       PROCEDURE DIVISION USING BY VALUE L.
           MOVE L TO LE
           DISPLAY LE.
       END METHOD M.
       END OBJECT.
       END CLASS W1U2UM4BK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1U2UM4B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1U2UM4BK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1U2UM4BK.
       01 N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1U2UM4BK "NEW" RETURNING O
<<         INVOKE O "M" USING BY CONTENT N
           STOP RUN.
       END PROGRAM W1U2UM4B.
