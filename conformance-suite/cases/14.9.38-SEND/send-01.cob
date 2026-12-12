      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: send-no-server
      *> rules: [GR-14.9.38.4-2, GR-14.9.38.4-3, GR-14.9.38.4-5, GR-14.9.38.4-6]
      *> accept: [2023]
      *> requires: [A.3-4]
      *> portable: unverified
      *>---
      *> ISO 14.9.38.4 GR5: "Message-server-name-1 or literal-1 identify a message server run unit. If such a run
      *> unit is not identified, the EC-MCS-NO-SERVER exception condition is set to exist, and the execution of the
      *> SEND statement is unsuccessful."  GR3 a): an unsuccessful SEND with an ON EXCEPTION phrase transfers control
      *> to imperative-statement-1.  GR2: a successful SEND ignores ON EXCEPTION.  GR6: data-name-1 is set only when
      *> the SEND is successful.  14.6.13.1.1: the condition is set to exist only if checking for it is enabled (here
      *> by the TURN directive), and NOTE 3 there leaves the results of an operation with checking off undefined as to
      *> the condition, so the ON EXCEPTION phrase is taken in both legs while EXCEPTION-STATUS names the condition
      *> only in the leg with checking on.
      *>   cite.py: OK  14.9.38.4 GR5  OK  14.9.38.4 GR3  OK  14.9.38.4 GR6  OK  14.6.13.1.1
      *> The test names no server and is itself a run unit that serves none; nothing can answer.
      *> EXPECTED VALUES, DERIVED:
      *>   leg 1 (checking on): the SEND is unsuccessful: ON EXCEPTION runs and EXCEPTION-STATUS is EC-MCS-NO-SERVER;
      *>         the tag stays NULL (GR6), and the NOT ON EXCEPTION phrase does not run.
      *>   leg 2 (checking off): the SEND is unsuccessful as well, so ON EXCEPTION runs and the tag stays NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDNOSRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT        USAGE MESSAGE-TAG.
       01 REQ-REC   PIC X(8) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           >>TURN EC-MCS-NO-SERVER CHECKING ON
           SEND TO "NOSUCHSERVER" FROM REQ-REC RETURNING MT
               ON EXCEPTION DISPLAY "LEG1 EXC " FUNCTION TRIM(
                   FUNCTION EXCEPTION-STATUS)
               NOT ON EXCEPTION DISPLAY "LEG1 OK"
           END-SEND.
           IF MT = NULL DISPLAY "LEG1 TAG=NULL" END-IF.
           >>TURN EC-MCS-NO-SERVER CHECKING OFF
           SEND TO "NOSUCHSERVER" FROM REQ-REC RETURNING MT
               ON EXCEPTION DISPLAY "LEG2 EXC"
               NOT ON EXCEPTION DISPLAY "LEG2 OK"
           END-SEND.
           IF MT = NULL DISPLAY "LEG2 TAG=NULL" END-IF.
           GOBACK.
       END PROGRAM SNDNOSRV.
      *>--- test
      *> id: send-response-no-requester
      *> rules: [GR-14.9.38.4-3, GR-14.9.38.4-7]
      *> accept: [2023]
      *> requires: [A.3-4]
      *> portable: unverified
      *>---
      *> ISO 14.9.38.4 GR7: "Data-name-2 shall contain a message tag that identifies a requestor run unit that was
      *> received by the current run unit via a RECEIVE statement and has not yet been responded to by a SEND
      *> statement in the current run unit. If data-name-2 does not identify such a run unit, ... the execution of the
      *> SEND statement is unsuccessful."  The standard prints the condition as EC-MCS-NO-RECEIVER, a name Table 13 does
      *> not list; this implementation raises Table 13's EC-MCS-NO-REQUESTER for a missing requestor
      *> (docs/CONFORMANCE.md D-MCS-NR, extended).  GR3 a): the ON EXCEPTION phrase is taken.
      *>   cite.py: OK  14.9.38.4 GR7  OK  14.9.38.4 GR3  OK  14.6.13.1.6
      *> The tag holds NULL (13.18.63.4 GR4): it identifies no requestor run unit that this run unit received.
      *> EXPECTED VALUES, DERIVED: the SEND Format 2 is unsuccessful, its ON EXCEPTION phrase runs, and with checking on
      *> for the condition EXCEPTION-STATUS names EC-MCS-NO-REQUESTER; the NOT ON EXCEPTION phrase does not run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDNOREQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RT        USAGE MESSAGE-TAG.
       01 REPLY-REC PIC X(8) VALUE "ANSWER".
       PROCEDURE DIVISION.
       MAIN-P.
           >>TURN EC-MCS-NO-REQUESTER CHECKING ON
           SEND TO RT FROM REPLY-REC
               ON EXCEPTION DISPLAY "EXC " FUNCTION TRIM(
                   FUNCTION EXCEPTION-STATUS)
               NOT ON EXCEPTION DISPLAY "OK"
           END-SEND.
           GOBACK.
       END PROGRAM SNDNOREQ.
      *>--- test
      *> id: send-group-holding-tag
      *> rules: [GR-14.9.38.4-4, GR-14.9.38.4-5, GR-14.9.38.4-6]
      *> accept: [2023]
      *> requires: [A.3-4]
      *> portable: unverified
      *>---
      *> ISO 14.9.38.3 SR3 lists the clauses the data description entries of identifier-1 or of any item subordinate to it shall not
      *> contain (ANY LENGTH, BASED, DYNAMIC-LENGTH, OBJECT-REFERENCE, OCCURS DEPENDING ON outside identifier-1, POINTER,
      *> FUNCTION-POINTER, PROGRAM-POINTER); USAGE MESSAGE-TAG is not among them, so a strongly-typed group that holds message tags
      *> (directly, in a table and in a nested group) is a legal message area.  GR4: "The message contains the content of" it.
      *> GR5: no run unit serves the name, so EC-MCS-NO-SERVER is set to exist (checking is on) and the SEND is unsuccessful; GR3 a):
      *> ON EXCEPTION runs; GR6: data-name-1 is set only when the SEND is successful, so MT stays NULL.
      *>   cite.py: OK  14.9.38.3 SR3  OK  14.9.38.4 GR4  OK  14.9.38.4 GR5  OK  14.9.38.4 GR6
      *> The tags the group holds are null (nothing in a run unit that serves no one can make another), and the statement is
      *> accepted and executed: the group and every tag in it is in the message, which no server takes.
      *> EXPECTED VALUES, DERIVED: the SEND is unsuccessful; ON EXCEPTION runs and EXCEPTION-STATUS is EC-MCS-NO-SERVER; the
      *> NOT ON EXCEPTION phrase does not run; the tag MT stays NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDGRPTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT        USAGE MESSAGE-TAG.
       01 TG IS TYPEDEF STRONG.
          05 TGA PIC X(3) VALUE "ABC".
          05 TGT USAGE MESSAGE-TAG.
          05 TGU USAGE MESSAGE-TAG OCCURS 2.
          05 TGN.
             10 TGM USAGE MESSAGE-TAG.
             10 TGZ PIC X(2) VALUE "ZZ".
       01 G1 TYPE TG.
       PROCEDURE DIVISION.
       MAIN-P.
           >>TURN EC-MCS-NO-SERVER CHECKING ON
           SEND TO "NOSUCHSERVER" FROM G1 RETURNING MT
               ON EXCEPTION DISPLAY "EXC " FUNCTION TRIM(
                   FUNCTION EXCEPTION-STATUS)
               NOT ON EXCEPTION DISPLAY "OK"
           END-SEND.
           IF MT = NULL DISPLAY "MT=NULL" END-IF.
           GOBACK.
       END PROGRAM SNDGRPTG.
      *>--- test
      *> id: send-var-group-holding-tag
      *> rules: [GR-14.9.38.4-4, GR-14.9.38.4-5, GR-14.9.38.4-6]
      *> accept: [2023]
      *> requires: [A.3-4]
      *> portable: unverified
      *>---
      *> ISO 14.9.38.3 SR3 lists the clauses the data description entries of identifier-1 or of any item subordinate to it shall not
      *> contain (ANY LENGTH, BASED, DYNAMIC-LENGTH, OBJECT-REFERENCE, OCCURS DEPENDING ON outside identifier-1, POINTER,
      *> FUNCTION-POINTER, PROGRAM-POINTER); neither USAGE MESSAGE-TAG nor OCCURS DYNAMIC is among them, so a strongly-typed
      *> VARIABLE-LENGTH group (an OCCURS DYNAMIC table) that holds a message tag is a legal message area.  GR4: "The message contains the content of" it.
      *> GR5: no run unit serves the name, so EC-MCS-NO-SERVER is set to exist (checking is on) and the SEND is unsuccessful; GR3 a):
      *> ON EXCEPTION runs; GR6: data-name-1 is set only when the SEND is successful, so MT stays NULL.
      *>   cite.py: OK  14.9.38.3 SR3  OK  14.9.38.4 GR4  OK  14.9.38.4 GR5  OK  14.9.38.4 GR6
      *> The tags the group holds are null (nothing in a run unit that serves no one can make another), and the statement is
      *> accepted and executed: the group and every tag in it is in the message, which no server takes.
      *> EXPECTED VALUES, DERIVED: the SEND is unsuccessful; ON EXCEPTION runs and EXCEPTION-STATUS is EC-MCS-NO-SERVER; the
      *> NOT ON EXCEPTION phrase does not run; the tag MT stays NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDVGRTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT        USAGE MESSAGE-TAG.
       01 TG IS TYPEDEF STRONG.
          05 TGA PIC X(3) VALUE "ABC".
          05 TGT USAGE MESSAGE-TAG.
          05 TGU PIC X OCCURS DYNAMIC FROM 2 TO 4.
       01 G1 TYPE TG.
       PROCEDURE DIVISION.
       MAIN-P.
           >>TURN EC-MCS-NO-SERVER CHECKING ON
           SEND TO "NOSUCHSERVER" FROM G1 RETURNING MT
               ON EXCEPTION DISPLAY "EXC " FUNCTION TRIM(
                   FUNCTION EXCEPTION-STATUS)
               NOT ON EXCEPTION DISPLAY "OK"
           END-SEND.
           IF MT = NULL DISPLAY "MT=NULL" END-IF.
           GOBACK.
       END PROGRAM SNDVGRTG.
