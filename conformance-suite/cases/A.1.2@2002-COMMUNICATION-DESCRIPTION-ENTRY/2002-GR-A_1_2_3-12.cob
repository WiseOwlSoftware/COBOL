      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-12
      *> rules: [2002-GR-A.1.2.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR12 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: With no means in the 2002 text for a
      *> program to make the MCS queue a message or segment, which
      *> outcome can a program show from data-name-9 being set to 3, 2,
      *> 1 or 0? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDKEY9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(4).
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           END KEY IS CD-END-KEY
           TEXT LENGTH IS CD-TEXT-LEN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (CD-END-KEY) TO WS-LEN
           DISPLAY WS-LEN
           IF WS-LEN = 1
               DISPLAY "END KEY ONE POSITION"
           ELSE
               DISPLAY "END KEY WRONG SIZE"
           END-IF
           STOP RUN.
