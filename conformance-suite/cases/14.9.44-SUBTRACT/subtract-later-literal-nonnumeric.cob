      *>--- conformance-case
      *> id: subtract-later-literal-nonnumeric
      *> rules: [SR-14.9.44.3-3, 2014-SR-14.9.40.2-3,
      *>     2002-SR-14.8.40.2-3, 1985-SR-VI.6.26.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: subtract-operand-refusal-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.3 SR3: "Literal-1 and literal-2 shall be numeric
      *> literals." The first literal-1 of the marked line is numeric
      *> and the second is alphanumeric. A compiler that looks at the
      *> first subtrahend alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLATER.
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
<<         SUBTRACT 1 "12" FROM N.
           SUBTRACT 1 FROM 20 GIVING G.
           SUBTRACT 1 FROM 20 GIVING GE.
           MOVE N TO PN.
           MOVE G TO PG.
           DISPLAY PN " " PG " " GE.
           STOP RUN.
