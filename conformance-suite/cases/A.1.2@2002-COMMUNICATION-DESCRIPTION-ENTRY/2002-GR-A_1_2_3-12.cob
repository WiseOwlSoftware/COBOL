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
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR12: data-name-9 'is set only by the MCS as
      *> part of the execution of a RECEIVE statement'; the program has
      *> no RECEIVE, and DISPLAY WS-LEN shows an unedited numeric item;
      *> what the text leaves to the implementor, which this test does
      *> not show: The communication facility of Annex A (CD entries,
      *> RECEIVE, the MCS) is an optional element an implementation may
      *> omit. The END KEY values come only from an MCS during RECEIVE,
      *> so no portable program can show them; only acceptance of the
      *> form; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDKEY9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(4) VALUE 0.
       01 WS-LEN-ED PIC Z(3)9.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           END KEY IS CD-END-KEY
           TEXT LENGTH IS CD-TEXT-LEN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (CD-END-KEY) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-ED
           DISPLAY WS-LEN-ED
           IF WS-LEN = 1
               DISPLAY "END KEY ONE POSITION"
           ELSE
               DISPLAY "END KEY WRONG SIZE"
           END-IF
           STOP RUN.
