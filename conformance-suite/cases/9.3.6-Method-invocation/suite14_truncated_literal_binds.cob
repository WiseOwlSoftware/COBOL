      *>--- conformance-case
      *> id: suite14_truncated_literal_binds
      *> rules: [GR-9.3.6-L3.4, 2014-GR-9.3.6-L3.4, GR-9.3.6-L3.5,
      *>    2014-GR-9.3.6-L3.5, GR-9.3.6-L2.5, 2014-GR-9.3.6-L2.5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:9.3.6 GRL3.4: "If the sending data item is a literal, the
      *> MOVE statement shall not cause truncation."
      *> Each literal would be truncated by the MOVE to the parameter,
      *> so no method matches at first; because an invocation parameter
      *> is a literal, the search is repeated without that requirement
      *> and the method is bound. It receives the first three characters
      *> and the two low-order digits.
      *> "if any invocation parameter is a literal, steps 3 and 4 are
      *> repeated" (§2023:9.3.6): TAKE-BOTH has two arguments, and only
      *> the second is a literal. Fails if the steps are repeated only
      *> where every argument, or the first one, is a literal.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1UN3KHLK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE-TEXT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(3).
       PROCEDURE DIVISION USING L.
           DISPLAY "TEXT " L.
       END METHOD TAKE-TEXT.
       METHOD-ID. TAKE-NUMBER.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LE PIC Z9.
       LINKAGE SECTION.
       01 L PIC 99.
       PROCEDURE DIVISION USING BY VALUE L.
           MOVE L TO LE
           DISPLAY "NUMBER " LE.
       END METHOD TAKE-NUMBER.
       METHOD-ID. TAKE-BOTH.
       DATA DIVISION.
       LINKAGE SECTION.
       01 D PIC 9.
       01 L PIC X(3).
       PROCEDURE DIVISION USING D L.
           DISPLAY "BOTH " L.
       END METHOD TAKE-BOTH.
       END OBJECT.
       END CLASS W1UN3KHLK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1UN3KHL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1UN3KHLK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1UN3KHLK.
       01 U PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1UN3KHLK "NEW" RETURNING O
           INVOKE O "TAKE-TEXT" USING BY CONTENT "ABCDE"
           INVOKE O "TAKE-NUMBER" USING BY VALUE 345
           INVOKE O "TAKE-BOTH" USING BY CONTENT U BY CONTENT "ABCDE"
           STOP RUN.
       END PROGRAM W1UN3KHL.
