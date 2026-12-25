      *>--- conformance-case
      *> id: argument-left-out-optional-not-trailing
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1, SR-14.8.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: argument_for_each_formal_optional_not_trailing
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.1 (§2014:14.8.1, §2002:14.7.1): the number of
      *> arguments shall equal the number of formal parameters, "with
      *> the exception of trailing formal parameters that are specified
      *> with an OPTIONAL phrase in the procedure division header".
      *> The first formal parameter is OPTIONAL and the second, the
      *> trailing one, is not, so one argument is too few. The control
      *> passes two. Fails if the marked line is accepted in silence, as
      *> by a compiler that asks for as many arguments as there are
      *> formal parameters without OPTIONAL, wherever they stand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504OPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       01 B PIC X(3) VALUE "DEF".
       PROCEDURE DIVISION.
<<         CALL "M504OPTS" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504OPTS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING OPTIONAL X Y.
           DISPLAY Y
           EXIT PROGRAM.
       END PROGRAM M504OPTS.
       END PROGRAM M504OPT.
