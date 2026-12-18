      *>--- conformance-case
      *> id: 2002-GR-8_1_1-p4
      *> rules: [2002-GR-8.1.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.1.1 p4 (Character sets). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Must the computer's national coded character set contain the
      *> alphanumeric characters (e.g. HELLO), so NATIONAL-OF/DISPLAY-OF
      *> round-trips? Or is that implementor-defined as the sets may be
      *> disjoint? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSETS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ITEM PIC X(5) USAGE DISPLAY VALUE "HELLO".
       01 N-ITEM PIC N(5) USAGE NATIONAL.
       01 B-ITEM PIC X(5) USAGE DISPLAY.
       01 LEN-ITEM PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION NATIONAL-OF(A-ITEM) TO N-ITEM
           MOVE FUNCTION DISPLAY-OF(N-ITEM) TO B-ITEM
           DISPLAY B-ITEM
           IF B-ITEM = A-ITEM
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           IF N-ITEM = A-ITEM
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           MOVE FUNCTION LENGTH(N-ITEM) TO LEN-ITEM
           DISPLAY LEN-ITEM
           STOP RUN.
