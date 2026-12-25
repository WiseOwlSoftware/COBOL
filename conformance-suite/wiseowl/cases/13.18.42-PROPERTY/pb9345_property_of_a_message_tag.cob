      *>--- conformance-case
      *> id: pb9345_property_of_a_message_tag
      *> rules: [GR-13.18.42.4-1, GR-13.18.42.4-2]
      *> accept: {from: 2023}
      *> files: [pb9345-tag-server.cbl]
      *> servers: {Balance: pb9345-tag-server.cbl}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.42.4 GR1 and GR2: for a subject of class message-tag
      *> the implicit methods of the PROPERTY clause have the statements
      *> "SET LS-data-name TO data-name" and "SET data-name TO
      *> LS-data-name". A tag that identifies a message comes from a
      *> message exchange alone, so this test starts the server run unit
      *> Balance (the servers field), which no portable program can do.
      *> The SEND gives the tag (§2023:14.9.38.4 GR6). It goes through the
      *> SET method of the property and comes back through the GET method,
      *> and the RECEIVE statement takes the reply of the server from
      *> the tag that came back (§2023:14.9.31.4 GR1 b). A compiler that
      *> loses the tag in one of the methods shows it as LOST, and its
      *> RECEIVE has no reply.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9345HOLDER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG USAGE MESSAGE-TAG PROPERTY.
       END OBJECT.
       END CLASS PB9345HOLDER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9345PT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB9345HOLDER
           PROPERTY TG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "ACCT-042".
       01 WS-TAG USAGE MESSAGE-TAG.
       01 WS-BACK USAGE MESSAGE-TAG.
       01 WS-BUF PIC X(8) VALUE SPACES.
       01 WS-LEN PIC 9(4) VALUE ZERO.
       01 O USAGE OBJECT REFERENCE PB9345HOLDER.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO "BALANCE" FROM WS-MSG RETURNING WS-TAG
           END-SEND.
           INVOKE PB9345HOLDER "NEW" RETURNING O.
           SET TG OF O TO WS-TAG.
           SET WS-BACK TO TG OF O.
           IF WS-BACK NOT = NULL AND WS-BACK = WS-TAG
               DISPLAY "KEPT"
               RECEIVE WS-BACK GIVING WS-BUF WS-LEN
               END-RECEIVE
               DISPLAY "GOT " WS-BUF
           ELSE
               DISPLAY "LOST"
           END-IF.
           STOP RUN.
