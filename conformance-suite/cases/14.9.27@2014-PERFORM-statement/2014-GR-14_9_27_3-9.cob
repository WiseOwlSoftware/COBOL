      *>--- conformance-case
      *> id: 2014-GR-14_9_27_3-9
      *> rules: [2014-GR-14.9.27.3-9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.27.3 GR9 (PERFORM statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR9D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       01 V PIC 9.
       01 M PIC 9.
       01 K PIC 9.
       01 N PIC 9.
       01 AE PIC 9.
       01 BE PIC 9.
       01 C PIC 9.
       01 FT VALUE "12".
          05 F PIC 9 OCCURS 2.
       01 ET.
          05 E PIC 9 OCCURS 2 VALUE 0.
       01 T.
          05 TE PIC X OCCURS 5 INDEXED BY IX.
       01 OUT-L PIC X(30).
       01 P PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO OUT-L
           MOVE 1 TO P
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
                   AFTER B FROM A BY 1 UNTIL B > 3
               STRING A B " " DELIMITED BY SIZE INTO OUT-L
                   WITH POINTER P
           END-PERFORM
           DISPLAY "ORDER [" OUT-L (1:P - 1) "]"
           MOVE A TO AE
           MOVE B TO BE
           DISPLAY "ORDER-END " AE " " BE
           MOVE SPACES TO OUT-L
           MOVE 1 TO P
           MOVE 1 TO V
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 2
                   AFTER B FROM V BY 1 UNTIL B > 3
               STRING A B " " DELIMITED BY SIZE INTO OUT-L
                   WITH POINTER P
               MOVE 3 TO V
           END-PERFORM
           DISPLAY "INIT-VAR [" OUT-L (1:P - 1) "]"
           MOVE SPACES TO OUT-L
           MOVE 1 TO P
           MOVE 1 TO M
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 2
                   AFTER B FROM F (M) BY 1 UNTIL B > 3
               STRING A B " " DELIMITED BY SIZE INTO OUT-L
                   WITH POINTER P
               MOVE 2 TO M
           END-PERFORM
           DISPLAY "FROM-SUB [" OUT-L (1:P - 1) "]"
           MOVE 1 TO K
           MOVE 0 TO C
           PERFORM VARYING E (K) FROM 1 BY 1 UNTIL E (K) > 3
               ADD 1 TO C
               MOVE 2 TO K
           END-PERFORM
           MOVE E (1) TO AE
           MOVE E (2) TO BE
           DISPLAY "IND-SUB C=" C " E1=" AE " E2=" BE
           MOVE SPACES TO OUT-L
           MOVE 1 TO P
           SET IX TO 2
           PERFORM VARYING N FROM IX BY 1 UNTIL N > 4
               STRING N DELIMITED BY SIZE INTO OUT-L
                   WITH POINTER P
           END-PERFORM
           DISPLAY "FROM-IX [" OUT-L (1:P - 1) "]"
           STOP RUN.
