*>--- conformance-case
*> id: pb6488-s2-rel-numeric-2002
*> rules: [GR-8.8.4.2.1-6]
*> source-format: free
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb1468-relation-numeric-not-integer, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> ISO 8.8.4.2.1 defines a numeric operand against an alphanumeric one only as item 6, "Two operands where
      *> one is a numeric integer and the other is class alphanumeric or national", and 8.8.4.2.5: "The numeric
      *> integer operand shall be an integer literal or an integer numeric data item of usage display or
      *> national." NB is USAGE COMP, so the pair has no defined comparison (COBOL2532); before kb/Work PB1468
      *> it compiled clean and ran as a character comparison of NB's text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2RELNUMERIC2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NB PIC 9(4) COMP VALUE 12.
       01 XA PIC X(4) VALUE "0012".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NB = XA DISPLAY "Y" ELSE DISPLAY "N" END-IF
           STOP RUN.
