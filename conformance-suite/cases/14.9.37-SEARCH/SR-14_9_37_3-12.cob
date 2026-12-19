      *>--- conformance-case
      *> id: SR-14_9_37_3-12
      *> rules: [SR-14.9.37.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.37.3 SR12 (SEARCH statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.37.3 SR12) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-INIT PIC X(15) VALUE "01A02B03C04D05E".
       01 TBL REDEFINES TBL-INIT.
          05 ENT OCCURS 5 TIMES
                ASCENDING KEY IS K
                INDEXED BY IX.
             10 K PIC 99.
             10 V PIC X.
       01 WANT-G.
          05 WG PIC 99 VALUE 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEARCH ALL ENT
             AT END
               DISPLAY "NOT FOUND"
             WHEN K (IX) = WANT-G
               DISPLAY "FOUND " V (IX)
           END-SEARCH
           MOVE 9 TO WG
           SEARCH ALL ENT
             AT END
               DISPLAY "NOT FOUND"
             WHEN K (IX) = WANT-G
               DISPLAY "FOUND " V (IX)
           END-SEARCH
           STOP RUN.
