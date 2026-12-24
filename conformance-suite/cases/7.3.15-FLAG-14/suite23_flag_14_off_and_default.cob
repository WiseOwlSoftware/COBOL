      *>--- conformance-case
      *> id: suite23_flag_14_off_and_default
      *> rules: [GR-7.3.15.4-3, GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR3: "If OFF is specified, flagging for the
      *> selected option or options is disabled." GR5: "If the FLAG-14
      *> directive is not specified, the default for all options is
      *> off."
      *> E1 has a clause that VALUE-ZERO and NUM-ED-ZERO-FIGCONST flag
      *> and stands before any directive; E2 stands after OFF for the
      *> two options, E3 after OFF for all of them. The program is
      *> translated and runs as if there were no directive. That no
      *> warning is given is not in the output, for the form of a
      *> warning is the implementor's:
      *> suite23_flag_14_warnings_in_the_listing shows it for WiseOwl
      *> COBOL.
      *> Fails if a directive with OFF is refused or changes what the
      *> clauses do.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14OF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC ZZ9 VALUE ZERO.
       >>FLAG-14 VALUE-ZERO NUM-ED-ZERO-FIGCONST ON
       >>FLAG-14 VALUE-ZERO NUM-ED-ZERO-FIGCONST OFF
       01 E2 PIC Z9 VALUE ZERO.
       >>FLAG-14 ALL ON
       >>FLAG-14 ALL OFF
       01 E3 PIC 9.9 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" E1 "][" E2 "][" E3 "]"
           STOP RUN.
