      *>--- conformance-case
      *> id: subtract-1985-second-receiving-edited
      *> rules: [1985-SR-VI.6.26.3-1,
      *>    2002-SR-14.8.40.2-2, 2014-SR-14.9.40.2-2,
      *>    SR-14.9.44.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: subtract-operand-lists-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR1: "Each identifier must refer to a numeric
      *> elementary item". NE, the second receiver of
      *> format 1, is numeric edited. Fails if only the first receiver is
      *> checked.
      *> §2023:14.9.44.3 SR2: "Identifier-1 and identifier-2 shall reference
      *> numeric data items." (§2014:14.9.40.2, §2002:14.8.40.2 likewise.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLST2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 50.
       01  M PIC 9(4) VALUE 20.
       01  G PIC 9(4) VALUE 0.
       01  GE PIC ZZZ9.
       01  NE PIC ZZZ9.
       01  XA PIC X(4) VALUE "0012".
       01  PN PIC ZZZ9.
       01  PM PIC ZZZ9.
       01  PG PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO GE.
           MOVE 0 TO NE.
           SUBTRACT 1 M FROM N.
           PERFORM SHOW-P.
<<         SUBTRACT 1 FROM N NE.
           PERFORM SHOW-P.
           SUBTRACT 1 FROM 20 GIVING G GE.
           PERFORM SHOW-P.
           SUBTRACT 1 5 FROM N.
           PERFORM SHOW-P.
           STOP RUN.
       SHOW-P.
           MOVE N TO PN.
           MOVE M TO PM.
           MOVE G TO PG.
           DISPLAY PN PM PG GE.
