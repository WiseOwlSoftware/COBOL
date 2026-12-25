      *>--- conformance-case
      *> id: r85-end-receive-ends-the-statement
      *> rules: [1985-GR-XIV.3.5.4-11]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.5.4 GR11: "The END-RECEIVE phrase delimits the scope
      *> of the RECEIVE statement."
      *> The message control system does not know the queue, so "control
      *> is then transferred as if data had been made available" (GR5 c)
      *> and the NO DATA phrase is not executed. The DISPLAY statement
      *> after END-RECEIVE is not in the scope of the RECEIVE statement,
      *> so it is executed. Fails if the DISPLAY is taken into the NO
      *> DATA phrase: AFTER is then not displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7EERC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BUF PIC X(10).
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           SYMBOLIC SUB-QUEUE-1 IS IN-S1
           SYMBOLIC SUB-QUEUE-2 IS IN-S2
           SYMBOLIC SUB-QUEUE-3 IS IN-S3
           MESSAGE DATE IS IN-DATE
           MESSAGE TIME IS IN-TIME
           SYMBOLIC SOURCE IS IN-SRC
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STAT
           MESSAGE COUNT IS IN-CNT.
       PROCEDURE DIVISION.
       P1.
           MOVE "NOQUEUE" TO IN-Q.
           MOVE SPACES TO IN-S1 IN-S2 IN-S3.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA"
           END-RECEIVE
           DISPLAY "AFTER".
           STOP RUN.
