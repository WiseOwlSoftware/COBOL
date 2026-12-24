      *>--- conformance-case
      *> id: 2002-GR-12_2_6_3-17
      *> rules: [2002-GR-12.2.6.3-17]
      *> accept: [2002]
      *> requires: [2002-B.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the allowable content of literal-9 is the
      *> implementor's (§2002:12.2.6.3 GR17; §2002:B.1 item 105), so an
      *> implementation that supports ISO/IEC 14651 may refuse
      *> "ISO14651_2001_TABLE1"; no literal is portable (§2002:B.3 GR8
      *> obliges acceptance of the syntax only where 14651 is not
      *> supported).
      *> §2002:12.2.6.3 GR17 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR17: ordering-name-1 references an ordering table
      *> constructed in accordance with ISO/IEC 14651:2001 and
      *> identified by literal-9; what the text leaves to the
      *> implementor, which this test does not show: GR17: 'The
      *> implementor specifies the allowable content of literal-9.'
      *> Whether "ISO14651_2001_TABLE1" names a table is open. B.3 item
      *> 8 leaves ORDER TABLE support to the processor; only the syntax
      *> must be accepted (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-8); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE ISO-ORDER IS "ISO14651_2001_TABLE1".
       PROCEDURE DIVISION.
           DISPLAY "ORDER TABLE DECLARED"
           STOP RUN.
