      *>--- conformance-case
      *> id: argument-locale-name-on-the-argument-alone
      *> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
      *>    2002-SR-14.7.1.2.1-L2.2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the exception among its general rules; both operands
      *>    are in the compilation group"}
      *> control: argument_locale_same
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2 (§2014:14.8.1.2.1, §2002:14.7.1.2.1): locale
      *> specifications of an argument and a formal parameter match if
      *> and only if "both specify the LOCALE phrase without a
      *> locale-name or both specify the LOCALE phrase with the same
      *> external identification".
      *> The argument names a locale and the formal parameter none. The
      *> control names none in both.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that compares the names only when the formal parameter
      *> has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031AL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS SUITE-LOCALE-2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC Z(4)9.99 LOCALE IS US SIZE IS 20.
       PROCEDURE DIVISION.
<<         CALL "M1031ALS" AS NESTED USING X
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031ALS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC Z(4)9.99 LOCALE SIZE IS 20.
       PROCEDURE DIVISION USING L.
           MOVE 5 TO L
           EXIT PROGRAM.
       END PROGRAM M1031ALS.
       END PROGRAM M1031AL.
