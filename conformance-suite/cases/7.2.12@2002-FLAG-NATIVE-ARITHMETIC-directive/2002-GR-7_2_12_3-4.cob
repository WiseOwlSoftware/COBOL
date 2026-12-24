      *>--- conformance-case
      *> id: 2002-GR-7_2_12_3-4
      *> rules: [2002-GR-7.2.12.3-4]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-4]
      *> source-format: fixed
      *>---
      *> §2002:7.2.12.3 GR4: "If native arithmetic is in effect, no flagging
      *> of native arithmetic occurs." ARITHMETIC IS NATIVE with the
      *> directive ON, and ADD B TO R with B of usage binary-long, the
      *> operation that is flagged under standard arithmetic. A suite case
      *> states no absence of a warning, so Flag85DirectiveTests asserts that
      *> none is raised; this case pins the program's result, 07.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLAGNAT4.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE BINARY-LONG VALUE 7.
       01 R PIC 99 VALUE 0.
       01 R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>FLAG-NATIVE-ARITHMETIC ON
           ADD B TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
