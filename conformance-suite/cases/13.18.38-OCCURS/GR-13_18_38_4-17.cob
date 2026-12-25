      *>--- conformance-case
      *> id: GR-13_18_38_4-17
      *> rules: [GR-13.18.38.4-17, DOC-A.4.4-2, GR-8.5.1.3.3-p1,
      *>    GR-8.5.1.3.3-p2, SR-8.10-T1.17, 2014-GR-8.5.1.6.3-p4,
      *>    2014-GR-13.18.38.3-17, GR-14.6.13.1.6-T13.9,
      *>    GR-8.5.1.9.1-p4, FMT-13.18.38.2, 2014-FMT-13.18.38.1,
      *>    2014-SR-8.10-T1.11, 2014-GR-14.6.12.1.5-T14.8,
      *>    2014-DOC-A.4.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR17 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.38.4 GR17) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-ELEM PIC X(3) OCCURS DYNAMIC
             CAPACITY IN WS-CAP FROM 1 TO 3 INITIALIZED.
       01 WS-C PIC 99.
       01  WS-C-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "AAA" TO WS-ELEM (1)
           MOVE "BBB" TO WS-ELEM (2)
           MOVE "CCC" TO WS-ELEM (3)
           MOVE WS-CAP TO WS-C
           MOVE WS-C TO WS-C-E
           DISPLAY "CAP " WS-C-E
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "WITHIN EXPECTED"
           ELSE
               DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           END-IF
           MOVE "DDD" TO WS-ELEM (4)
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           MOVE WS-CAP TO WS-C
           MOVE WS-C TO WS-C-E
           DISPLAY "CAP " WS-C-E " " WS-ELEM (4)
           STOP RUN.
