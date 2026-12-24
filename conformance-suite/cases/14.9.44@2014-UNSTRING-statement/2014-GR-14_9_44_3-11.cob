      *>--- conformance-case
      *> id: 2014-GR-14_9_44_3-11
      *> rules: [2014-GR-14.9.44.3-11]
      *> accept: [2014]
      *> requires: [2014-A.3-9, 2014-A.3-17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.44.3 GR11 (UNSTRING statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014:14.9.44.3 GR11e: the count is moved to identifier-6 by
      *> the rules for an elementary move: 12 examined characters into
      *> PIC 9 keep the low-order digit (2), into S99 with a separate
      *> sign give +12, into binary and national items 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D11E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(15) VALUE "ABCDEFGHIJKL,ZZ".
       01 X PIC X(12).
       01 C1 PIC 9 VALUE 7.
       01 C2 PIC S99 SIGN LEADING SEPARATE VALUE -7.
       01 C2X REDEFINES C2 PIC X(3).
       01 C3 PIC 99 USAGE BINARY VALUE 7.
       01 C4 PIC 99 USAGE NATIONAL VALUE 7.
       01 C5 PIC 9 USAGE PACKED-DECIMAL VALUE 7.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           UNSTRING S DELIMITED BY "," INTO X COUNT IN C1
           MOVE C1 TO E
           DISPLAY "C1=" E
           UNSTRING S DELIMITED BY "," INTO X COUNT IN C2
           DISPLAY "C2=" C2X
           UNSTRING S DELIMITED BY "," INTO X COUNT IN C3
           MOVE C3 TO E
           DISPLAY "C3=" E
           UNSTRING S DELIMITED BY "," INTO X COUNT IN C4
           MOVE C4 TO E
           DISPLAY "C4=" E
           UNSTRING S DELIMITED BY "," INTO X COUNT IN C5
           MOVE C5 TO E
           DISPLAY "C5=" E
           STOP RUN.
