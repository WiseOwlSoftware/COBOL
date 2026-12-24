      *>--- conformance-case
      *> id: 2002-GR-7_2_12_3-5
      *> rules: [2002-GR-7.2.12.3-5]
      *> accept: [2002, 2014]
      *> requires: [A.3-16, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:7.2.12.3 GR5: "If the FLAG-NATIVE-ARITHMETIC directive is not
      *> specified, the default is off." Under ARITHMETIC IS STANDARD with no
      *> directive, ADD B TO R with B of usage binary-long draws nothing
      *> (asserted by Flag85DirectiveTests: a suite case states no absence of
      *> a warning); this case pins the program's result, 07.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLAGNAT5.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE BINARY-LONG VALUE 7.
       01 R PIC 99 VALUE 0.
       01 R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD B TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
