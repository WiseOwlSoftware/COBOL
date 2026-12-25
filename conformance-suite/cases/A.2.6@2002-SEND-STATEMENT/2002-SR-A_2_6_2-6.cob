      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-6
      *> rules: [2002-SR-A.2.6.2-6, 1985-SR-XIV.3.6.3-5]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR6: "Integer-1 or the value of the data item
      *> referenced by identifier-3 may be zero." §1985:XIV.3.6.3 SR5
      *> has the same words.
      *> No message control system knows the destination SUITE-NONE-1,
      *> so the status key is 20 after the SEND without the phrase and,
      *> since the zero is no error, after the SEND statements that
      *> advance zero lines by an integer and by a data item too.
      *> Fails if a zero is refused, or if the zero of WS-ADV is an
      *> error when the statement is executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(5) VALUE "HELLO".
       01 WS-ADV PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-DC
           TEXT LENGTH IS OUT-TL
           STATUS KEY IS OUT-SK
           SYMBOLIC DESTINATION IS OUT-SD.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-DC
           MOVE 5 TO OUT-TL
           MOVE "SUITE-NONE-1" TO OUT-SD
           MOVE "??" TO OUT-SK
           SEND OUT-CD FROM WS-MSG WITH EMI
           DISPLAY "NO PHRASE   " OUT-SK
           MOVE "??" TO OUT-SK
           SEND OUT-CD FROM WS-MSG WITH EMI
               AFTER ADVANCING 0 LINES
           DISPLAY "0 LINES     " OUT-SK
           MOVE "??" TO OUT-SK
           SEND OUT-CD FROM WS-MSG WITH EMI
               BEFORE ADVANCING WS-ADV LINES
           DISPLAY "BEFORE ZERO " OUT-SK
           MOVE "??" TO OUT-SK
           SEND OUT-CD FROM WS-MSG WITH EMI
               AFTER ADVANCING WS-ADV LINES
           DISPLAY "AFTER ZERO  " OUT-SK
           STOP RUN.
