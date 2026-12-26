      *>--- conformance-case
      *> id: dde-usage-binary-without-picture
      *> rules: [2002-SR-13.14.2-8, 2014-SR-13.16.2-8, SR-13.16.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: dde-usage-binary-without-picture-ok
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR8 (§2014:13.16.2 SR8, §2002:13.14.2 SR8):
      *> after the usages for which no PICTURE clause is allowed, "For
      *> any other entry describing an elementary item, a PICTURE
      *> clause shall be specified except as indicated in Syntax rule
      *> 9." BINARY is none of these usages, and X has no VALUE clause.
      *> A compiler that takes the entry as a full binary word fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEUBN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X USAGE BINARY.
       01  Y PIC Z(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1234 TO X
           MOVE X TO Y
           DISPLAY Y
           STOP RUN.
