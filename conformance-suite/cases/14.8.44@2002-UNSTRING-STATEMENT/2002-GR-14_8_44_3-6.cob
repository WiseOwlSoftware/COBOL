      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-6
      *> rules: [2002-GR-14.8.44.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR6 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTTAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC1   PIC X(8) VALUE "AB,CD,EF".
       01 WS-SRC2   PIC X(5) VALUE "AB,CD".
       01 WS-A      PIC X(2).
       01 WS-B      PIC X(2).
       01 WS-C      PIC X(2).
       01 WS-T      PIC 99 VALUE 5.
       01 WS-U      PIC 99 VALUE 0.
       01  WS-T-E PIC Z9.
       01  WS-U-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING WS-SRC1 DELIMITED BY ","
               INTO WS-A WS-B WS-C
               TALLYING IN WS-T
           END-UNSTRING
           MOVE WS-T TO WS-T-E
           DISPLAY WS-T-E
           MOVE "XX" TO WS-C
           UNSTRING WS-SRC2 DELIMITED BY ","
               INTO WS-A WS-B WS-C
               TALLYING IN WS-U
           END-UNSTRING
           MOVE WS-U TO WS-U-E
           DISPLAY WS-U-E
           DISPLAY WS-C
           STOP RUN.
