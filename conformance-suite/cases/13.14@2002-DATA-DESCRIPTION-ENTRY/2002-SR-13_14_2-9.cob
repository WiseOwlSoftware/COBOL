      *>--- conformance-case
      *> id: 2002-SR-13_14_2-9
      *> rules: [2002-SR-13.14.2-9, 2014-SR-13.16.2-9, SR-13.16.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR9 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The length is that of the literal's value: X"414243" has three
      *> characters, BX"A5" four boolean positions for each digit, and
      *> "AB" & "CDE" is equivalent to a literal of five characters
      *> (§2002:8.8.3.3 GR3). Fails if the digits are counted, or the
      *> first literal of the concatenation alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPLPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A VALUE "HELLO".
       01 WS-H VALUE X"414243".
       01 WS-B VALUE BX"A5".
       01 WS-C VALUE "AB" & "CDE".
       PROCEDURE DIVISION.
           DISPLAY "[" WS-A "]"
           MOVE "ABCDEFGH" TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE "AB" TO WS-A
           DISPLAY "[" WS-A "]"
           IF FUNCTION LENGTH (WS-H) = 3
               DISPLAY "HEXADECIMAL 3"
           ELSE
               DISPLAY "HEXADECIMAL WRONG"
           END-IF
           IF FUNCTION LENGTH (WS-B) = 8
               DISPLAY "HEXADECIMAL BOOLEAN 8"
           ELSE
               DISPLAY "HEXADECIMAL BOOLEAN WRONG"
           END-IF
           DISPLAY "[" WS-C "]"
           STOP RUN.
