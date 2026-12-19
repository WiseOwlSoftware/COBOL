      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-14
      *> rules: [2002-GR-14.8.44.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR14 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTALLY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC1 PIC X(8) VALUE "AB,CD,EF".
       01 SRC2 PIC X(5) VALUE "AB,CD".
       01 F1 PIC X(2).
       01 F2 PIC X(2).
       01 F3 PIC X(2).
       01 CNT PIC 99 VALUE 5.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING SRC1 DELIMITED BY ","
               INTO F1 F2 F3
               TALLYING IN CNT
           END-UNSTRING
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           MOVE 10 TO CNT
           MOVE SPACES TO F1 F2 F3
           UNSTRING SRC2 DELIMITED BY ","
               INTO F1 F2 F3
               TALLYING IN CNT
           END-UNSTRING
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           STOP RUN.
