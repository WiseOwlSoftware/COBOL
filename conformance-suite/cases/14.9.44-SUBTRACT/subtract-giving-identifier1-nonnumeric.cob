      *>--- conformance-case
      *> id: subtract-giving-identifier1-nonnumeric
      *> rules: [SR-14.9.44.3-2, 2014-SR-14.9.40.2-2,
      *>     2002-SR-14.8.40.2-2, 1985-SR-VI.6.26.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: subtract-operand-refusal-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.3 SR2 (§2014:14.9.40.2 SR2, §2002:14.8.40.2
      *> SR2): "Identifier-1 and identifier-2 shall reference numeric
      *> data items." §1985:VI.6.26.3 SR1: "Each identifier must refer
      *> to a numeric elementary item". The marked statement is of
      *> format 2 and its identifier-1 is alphanumeric. Fails if
      *> identifier-1 is checked in format 1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBGID1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XN PIC 9(4) VALUE 12.
       01 XA PIC X(4) VALUE "0012".
       01 N PIC 9(4) VALUE 50.
       01 M PIC 9(4) VALUE 20.
       01 NE PIC ZZZ9.
       01 G PIC 9(4).
       01 GE PIC ZZZ9 VALUE ZERO.
       01 XG PIC X(4).
       01 PN PIC Z9.
       01 PG PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT XN FROM N.
           SUBTRACT 1 FROM M GIVING G.
           SUBTRACT 1 FROM N.
           SUBTRACT 12 FROM N.
<<         SUBTRACT XA FROM 20 GIVING G.
           SUBTRACT 1 FROM 20 GIVING GE.
           MOVE N TO PN.
           MOVE G TO PG.
           DISPLAY PN " " PG " " GE.
           STOP RUN.
