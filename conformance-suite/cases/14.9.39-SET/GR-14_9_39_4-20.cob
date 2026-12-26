      *>--- conformance-case
      *> id: GR-14_9_39_4-20
      *> rules: [GR-14.9.39.4-20, GR-14.9.39.1-p1, FMT-14.9.39.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR20 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUPDN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "ABCDE".
          05 EL PIC X OCCURS 5 TIMES.
       01 PTR USAGE POINTER.
       01 P3 USAGE POINTER.
       01 N PIC 9 VALUE 2.
       01 B-CH PIC X BASED.
       PROCEDURE DIVISION.
           SET PTR TO ADDRESS OF EL(1)
           SET PTR UP BY FUNCTION BYTE-LENGTH(EL(1)) * N
           SET ADDRESS OF B-CH TO PTR
           DISPLAY B-CH
           SET P3 TO ADDRESS OF EL(3)
           IF PTR = P3
              DISPLAY "EQ"
           ELSE
              DISPLAY "NE"
           END-IF
           SET PTR DOWN BY FUNCTION BYTE-LENGTH(EL(1))
           SET ADDRESS OF B-CH TO PTR
           DISPLAY B-CH
           STOP RUN.
