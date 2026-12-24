      *>--- conformance-case
      *> id: suite23_sync_sign_position
      *> rules: [GR-13.18.55.4-7]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.55.4 GR7: "If the data description of an item
      *> contains an operational sign and any form of the SYNCHRONIZED
      *> clause, the sign of the item appears in the sign position
      *> explicitly or implicitly specified by the SIGN clause."
      *> Each signed item is redefined by characters of its own size:
      *> the unused bytes of its boundary "are not included in the
      *> bytes redefined when the elementary item is the object of a
      *> REDEFINES clause" (GR2). The separate sign is the leading or
      *> trailing character position (§2023:13.18.52.4 GR6a), "+" or
      *> "-" (GR6b).
      *> LEAD, TRAIL, LEFT and RIGHT write the SIGN clause themselves;
      *> GROUP has it from its group, which is the implicit form.
      *> Fails if a form of SYNCHRONIZED moves the sign to the other
      *> end or into a digit position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23SYSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  FILLER PIC X VALUE "p".
           05  A1 PIC S9(4) SIGN LEADING SEPARATE SYNC.
           05  X1 REDEFINES A1 PIC X(5).
           05  FILLER PIC X VALUE "p".
           05  A2 PIC S9(4) SIGN TRAILING SEPARATE SYNCHRONIZED.
           05  X2 REDEFINES A2 PIC X(5).
           05  FILLER PIC X VALUE "p".
           05  A3 PIC S9(4) SIGN LEADING SEPARATE SYNC LEFT.
           05  X3 REDEFINES A3 PIC X(5).
           05  FILLER PIC X VALUE "p".
           05  A4 PIC S9(4) SIGN TRAILING SEPARATE SYNC RIGHT.
           05  X4 REDEFINES A4 PIC X(5).
       01  G2 SIGN IS TRAILING SEPARATE CHARACTER.
           05  FILLER PIC X VALUE "p".
           05  A5 PIC S9(4) SYNC.
           05  X5 REDEFINES A5 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -42 TO A1 A2 A5.
           MOVE 42 TO A3 A4.
           DISPLAY "LEAD  [" X1 "]".
           DISPLAY "TRAIL [" X2 "]".
           DISPLAY "LEFT  [" X3 "]".
           DISPLAY "RIGHT [" X4 "]".
           DISPLAY "GROUP [" X5 "]".
           STOP RUN.
