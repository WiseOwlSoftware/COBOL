      *>--- conformance-case
      *> id: 2002-SR-C-p2
      *> rules: [2002-SR-C-p2, 2014-SR-B.1-p2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether MIDDLE DOT (00B7) is an extended letter
      *> depends on the implementor-defined compile-time coded
      *> character set (§2002:8.1.2.1 GR4a), so whether CEL·LA is
      *> accepted is the implementor's; the rule is about that
      *> character, so no rewrite keeps it.
      *> §2002:C p2 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDDOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CEL·LA     PIC X(6) VALUE "AMB PT".
       01  CELLA      PIC X(6) VALUE "SENSE".
       PROCEDURE DIVISION.
           DISPLAY CEL·LA
           DISPLAY CELLA
           MOVE "CANVI" TO CEL·LA
           DISPLAY CEL·LA
           DISPLAY CELLA
           STOP RUN.
