      *>--- conformance-case
      *> id: 2002-SR-13_16_42_2-14-legal
      *> rules: [SR-13.18.44.3-14, 2002-SR-13.16.42.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.42.2 SR14 (REDEFINES clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.44.3 SR14: data-name-2 is alphanumeric, and a group
      *> that is not strongly typed. Fails if it is refused or does not
      *> share its storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDEF14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 FLD-A PIC X(4) VALUE "1234".
          05 FLD-B REDEFINES FLD-A PIC 9(4).
       01 G1.
          05 G1-X PIC X(2) VALUE "AB".
          05 G1-Y PIC X(2) VALUE "CD".
       01 G2 REDEFINES G1 PIC X(4).
       01  FLD-B-E PIC ZZZ9.
       PROCEDURE DIVISION.
           ADD 1 TO FLD-B
           DISPLAY FLD-A
           MOVE FLD-B TO FLD-B-E
           DISPLAY FLD-B-E
           DISPLAY G2
           STOP RUN.
