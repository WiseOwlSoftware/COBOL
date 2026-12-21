      *>--- conformance-case
      *> id: GR-14_9_48_4-12
      *> rules: [GR-14.9.48.4-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.4 GR12 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTRPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(5) VALUE "AB,CD".
       01 F1 PIC X(2).
       01 F2 PIC X(2).
       01 P PIC 99 VALUE 1.
       01 T PIC 99 VALUE 5.
       01  P-E PIC Z9.
       01  T-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING WS-SRC DELIMITED BY ","
               INTO F1 F2
               WITH POINTER P
               TALLYING IN T
           END-UNSTRING
           DISPLAY F1 "/" F2
           MOVE P TO P-E
           MOVE T TO T-E
           DISPLAY "P=" P-E " T=" T-E
           MOVE 4 TO P
           MOVE 0 TO T
           MOVE SPACES TO F1
           UNSTRING WS-SRC DELIMITED BY ","
               INTO F1
               WITH POINTER P
               TALLYING IN T
           END-UNSTRING
           DISPLAY F1
           MOVE P TO P-E
           MOVE T TO T-E
           DISPLAY "P=" P-E " T=" T-E
           STOP RUN.
