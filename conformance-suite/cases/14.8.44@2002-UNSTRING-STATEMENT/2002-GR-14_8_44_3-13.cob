      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-13
      *> rules: [2002-GR-14.8.44.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR13 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC1 PIC X(7) VALUE "ABC,DEF".
       01 SRC2 PIC X(8) VALUE "AB,CD,EF".
       01 SRC3 PIC X(7) VALUE "XXAB,CD".
       01 R1 PIC X(3).
       01 R2 PIC X(3).
       01 PTR PIC 99.
       01  PTR-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 1 TO PTR
           UNSTRING SRC1 DELIMITED BY "," INTO R1 R2
               WITH POINTER PTR
           END-UNSTRING
           MOVE PTR TO PTR-E
           DISPLAY PTR-E
           MOVE 1 TO PTR
           UNSTRING SRC2 DELIMITED BY "," INTO R1 R2
               WITH POINTER PTR
           END-UNSTRING
           MOVE PTR TO PTR-E
           DISPLAY PTR-E
           MOVE 3 TO PTR
           UNSTRING SRC3 DELIMITED BY "," INTO R1 R2
               WITH POINTER PTR
           END-UNSTRING
           MOVE PTR TO PTR-E
           DISPLAY PTR-E
           STOP RUN.
