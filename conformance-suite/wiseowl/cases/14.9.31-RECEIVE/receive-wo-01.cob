      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4286-receive-giving-omitted-next-statement-read
      *> rules: [FMT-14.9.31.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4286 - the statements after an incomplete RECEIVE are read as written. ISO 14.9.31.2 prints
      *>   RECEIVE FROM data-name-1 GIVING identifier-1 data-name-2
      *>   cite.py: OK  14.9.31.2  (General format) - "identifier-1 data-name-2"
      *> so the bare GIVING omits both operands (the first fault, at DISPLAY). The MOVE after the DISPLAY omits
      *> its TO (14.9.25.2 Format 1 prints TO, underlined, before "{ identifier-2 }"; cite.py OK 14.9.25.2),
      *> a second fault of its own, and this refusal expects it. It can fail two ways: the deletion drops the
      *> DISPLAY (W-Y as identifier-1), or the recovery, having stopped at the DISPLAY for the missing
      *> identifier-1, consumes it at the missing data-name-2 (ANTLR's same-state guard, keyed on the state
      *> alone) and the rest of the sentence is lost into the RECEIVE: the MOVE's fault then went unreported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4286R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       01 W-Y PIC X(4).
       01 W-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM W-X GIVING
           DISPLAY W-Y
           MOVE 1 W-N.
           STOP RUN.
      *>--- test
      *> id: pb4286-receive-giving-operands-omitted
      *> rules: [FMT-14.9.31.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4286 - ISO 14.9.31.2 prints
      *>   RECEIVE FROM data-name-1 GIVING identifier-1 data-name-2
      *>   cite.py: OK  14.9.31.2  (General format) - "identifier-1 data-name-2"
      *> and neither operand after GIVING is bracketed, so a bare GIVING followed by the next statement omits both
      *> and the RECEIVE is in no format. The one fault is the DISPLAY where identifier-1 is due. The single-token
      *> deletion used to drop the DISPLAY because W-Y fits identifier-1, and the period then drew a second, false
      *> COBOL0001 where data-name-2 was due. Expected: the one COBOL0001 at DISPLAY (the count is pinned by
      *> ParseRecoveryDeletionTests.TheVerbOfACompleteNextStatement_IsNotDeleted). SEND and RECEIVE are the
      *> declined asynchronous messaging facility (docs/CONFORMANCE.md section 4 item 1), and declining it
      *> declines its behaviour, not the syntax of its statements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4286R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(4).
       01 W-Y PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM W-X GIVING
           DISPLAY W-Y.
           STOP RUN.
      *>--- test
      *> id: pb4700-receive-continue-after-undefined
      *> rules: [FMT-14.9.31.2]
      *> portable: unverified
      *>---
      *> RECEIVE ... CONTINUE AFTER NOSUCH-SEC SECONDS - arithmetic-expression-1 names nothing. Expected: COBOL1639.
      *> ISO §2023:8.4.2.1: "a statement shall contain a reference that uniquely identifies that resource" - the operand is
      *> printed by the §2023:14.9.31.2 general format, so it is read like any identifier (kb/Work PB4700, PB3594).
      *>   cite.py: OK  §2023:8.4.2.1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4700R3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT USAGE MESSAGE-TAG.
       01 REC PIC X(4).
       01 WS-LEN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM MT GIVING REC WS-LEN
               CONTINUE AFTER NOSUCH-SEC SECONDS
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb4700-receive-undefined-data-name-1
      *> rules: [FMT-14.9.31.2]
      *> portable: unverified
      *>---
      *> RECEIVE FROM NOSUCH-TAG GIVING REC WS-LEN - data-name-1 (the message tag) names nothing. Expected: COBOL1639.
      *> ISO §2023:8.4.2.1: "a statement shall contain a reference that uniquely identifies that resource" - the operand is
      *> printed by the §2023:14.9.31.2 general format, so it is read like any identifier (kb/Work PB4700, PB3594).
      *>   cite.py: OK  §2023:8.4.2.1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4700R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT USAGE MESSAGE-TAG.
       01 REC PIC X(4).
       01 WS-LEN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM NOSUCH-TAG GIVING REC WS-LEN
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb4700-receive-undefined-data-name-2
      *> rules: [FMT-14.9.31.2]
      *> portable: unverified
      *>---
      *> RECEIVE FROM MT GIVING REC NOSUCH-LEN - data-name-2 (the length) names nothing. Expected: COBOL1639.
      *> ISO §2023:8.4.2.1: "a statement shall contain a reference that uniquely identifies that resource" - the operand is
      *> printed by the §2023:14.9.31.2 general format, so it is read like any identifier (kb/Work PB4700, PB3594).
      *>   cite.py: OK  §2023:8.4.2.1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4700R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT USAGE MESSAGE-TAG.
       01 REC PIC X(4).
       01 WS-LEN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM MT GIVING REC NOSUCH-LEN
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb4743-receive-continue-message-not-received
      *> rules: [FMT-14.9.31.2]
      *> portable: unverified
      *>---
      *> RECEIVE MT GIVING WS-MSG WS-LEN CONTINUE AFTER MESSAGE FOO. Expected: COBOL0001 (a parse error at FOO).
      *> ISO 14.9.31.2 prints the phrase as "CONTINUE [AFTER] { arithmetic-expression-1 [SECONDS] | MESSAGE RECEIVED }":
      *> the word after MESSAGE is RECEIVED. The arm was messageKeyword cobolWord, so any word compiled.
      *>   cite.py: OK  14.9.31.2  (General format)  "MESSAGE RECEIVED"
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE MT GIVING WS-MSG WS-LEN
               CONTINUE AFTER MESSAGE FOO
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb4118-receive-data-name-1-subscripted
      *> rules: [FMT-14.9.31.2, SR-14.9.31.3-1]
      *> portable: unverified
      *>---
      *> RECEIVE FROM TBL(1) GIVING WS-BUF WS-LEN. Expected: COBOL2024 (data-name-1 subscripted).
      *> ISO 14.9.31.2 prints RECEIVE FROM data-name-1 GIVING identifier-1 data-name-2: data-name-1 and data-name-2 are
      *> NAMES, not identifiers, so neither carries a subscript (8.4.2.3.1) or a reference modifier (8.4.3.3.3 NOTE:
      *> "where data-name-n is used in a general format or syntax rule, then reference-modification is not permitted").
      *> identifier-1 may be either. Before kb/Work PB4118 DeclinedFacilityBinder resolved the three references without
      *> asking how they were written.
      *>   cite.py: OK  14.9.31.2  OK  8.4.2.3.1  OK  8.4.3.3.3 5)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4118R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAG   PIC X(8) VALUE "TAG".
       01 WS-BUF   PIC X(8) VALUE "NONE".
       01 WS-LEN   PIC 9(4) VALUE 0.
       01 GRP.
          05 TBL   PIC X(8) OCCURS 3.
          05 NTBL  PIC 9(4) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM TBL(1) GIVING WS-BUF WS-LEN
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb4743-receive-syntax-rules-accepted
      *> rules: [FMT-14.9.31.2, SR-14.9.31.3-1, SR-14.9.31.3-2, SR-14.9.31.3-3]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> The legal side of RECEIVE's syntax rules (ISO 14.9.31.3), each leg a statement the screens must NOT refuse:
      *>   SR1  data-name-1 is a message-tag data item: MT, USAGE MESSAGE-TAG.
      *>   SR2  identifier-1 and its subordinates carry none of the forbidden clauses, and an OCCURS DEPENDING ON whose
      *>        object lies WITHIN identifier-1 is none of them: REC-IN holds CNT and the table that depends on it.
      *>   SR3  data-name-2 is an integer data item of the class numeric: WS-LEN, PIC 9(4).
      *>   14.9.31.2  CONTINUE AFTER arithmetic-expression-1 SECONDS and CONTINUE AFTER MESSAGE RECEIVED.
      *>   cite.py: OK  14.9.31.3 1)  OK  14.9.31.3 2)  OK  14.9.31.3 3)  OK  14.9.31.2  "MESSAGE RECEIVED"
      *> RECEIVE is the asynchronous messaging facility (Annex A.3 item 4). This run unit serves no server name, so a RECEIVE
      *> of the NULL tag is EC-MCS-NO-REQUESTER at once (D-MCS-NR; 14.9.31.4 GR1 a): no requestor can address it) and is
      *> unsuccessful, which stores nothing. EXPECTED VALUES, DERIVED: the second RECEIVE, the only one with an ON EXCEPTION
      *> phrase, prints EXC (14.9.31.4 GR5 a)); WS-LEN keeps its VALUE 7, REC-FLAT keeps "FLAT" and CNT keeps 3; the tag stays
      *> NULL (13.18.63.4 GR4 gives a message-tag item the null content), and 8.8.4.2.14 makes the relation to NULL true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT        USAGE MESSAGE-TAG.
       01 REC-IN.
          05 CNT    PIC 9 VALUE 3.
          05 ITEMS  PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01 REC-FLAT  PIC X(8) VALUE "FLAT".
       01 WS-LEN    PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE MT GIVING REC-IN WS-LEN
           END-RECEIVE.
           RECEIVE FROM MT GIVING REC-FLAT WS-LEN
               CONTINUE AFTER 2 SECONDS
               ON EXCEPTION DISPLAY "EXC"
               NOT ON EXCEPTION DISPLAY "OK"
           END-RECEIVE.
           RECEIVE MT GIVING REC-FLAT WS-LEN
               CONTINUE AFTER MESSAGE RECEIVED
           END-RECEIVE.
           IF MT = NULL DISPLAY "TAG=NULL" END-IF.
           DISPLAY "LEN=" WS-LEN.
           DISPLAY "FLAT=" REC-FLAT.
           DISPLAY "CNT=" CNT.
           GOBACK.
       END PROGRAM PB4743R1.
      *>--- test
      *> id: pb4118-receive-data-name-2-reference-modified
      *> rules: [FMT-14.9.31.2, SR-14.9.31.3-3]
      *> portable: unverified
      *>---
      *> RECEIVE FROM WS-TAG GIVING WS-BUF WS-LEN(1:2). Expected: COBOL2024 (data-name-2 reference-modified).
      *> ISO 14.9.31.2 prints RECEIVE FROM data-name-1 GIVING identifier-1 data-name-2: data-name-1 and data-name-2 are
      *> NAMES, not identifiers, so neither carries a subscript (8.4.2.3.1) or a reference modifier (8.4.3.3.3 NOTE:
      *> "where data-name-n is used in a general format or syntax rule, then reference-modification is not permitted").
      *> identifier-1 may be either. Before kb/Work PB4118 DeclinedFacilityBinder resolved the three references without
      *> asking how they were written.
      *>   cite.py: OK  14.9.31.2  OK  8.4.2.3.1  OK  8.4.3.3.3 5)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4118R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAG   PIC X(8) VALUE "TAG".
       01 WS-BUF   PIC X(8) VALUE "NONE".
       01 WS-LEN   PIC 9(4) VALUE 0.
       01 GRP.
          05 TBL   PIC X(8) OCCURS 3.
          05 NTBL  PIC 9(4) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM WS-TAG GIVING WS-BUF WS-LEN(1:2)
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb3794_message_data_item_continue_phrase
      *> rules: [FMT-14.9.31.2, SR-8.3.2.1-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3794 - a data item named MESSAGE and the RECEIVE statement's CONTINUE ... MESSAGE RECEIVED phrase
      *> in one COBOL-2023 program. ISO 14.9.31.2 prints
      *>   [ CONTINUE AFTER { arithmetic-expression-1 SECONDS | MESSAGE RECEIVED } ]
      *>   cite.py: OK  14.9.31.2  (General format) - "MESSAGE RECEIVED"
      *> and the 2023 8.9 list reserves MESSAGE-TAG but not MESSAGE (cite.py: OK 8.9 "MESSAGE-TAG"), so 8.3.2.1 1)
      *> ("Reserved words shall not be used as user-defined words or system-names") does not bar the declaration.
      *> Each leg fails if the reservation gate's retype of the declared word reaches the phrase's keyword:
      *>   leg 1  CONTINUE AFTER MESSAGE RECEIVED - the keyword arm, every word written;
      *>   leg 2  CONTINUE MESSAGE RECEIVED - AFTER is an optional word of this format (kb/Work PB3751);
      *>   leg 3  CONTINUE AFTER MESSAGE SECONDS - the data item IS arithmetic-expression-1;
      *>   leg 4  CONTINUE MESSAGE + 1 - the data item inside an expression, SECONDS omitted.
      *> Before the fix leg 1 was refused with "unexpected 'RECEIVED'".
      *> RECEIVE is the asynchronous messaging facility (Annex A.3 item 4): this run unit serves no server name, so each RECEIVE
      *> of the NULL tag is EC-MCS-NO-REQUESTER at once (D-MCS-NR) and stores nothing, and the program's output is its own
      *> DISPLAYs. EXPECTED VALUES, DERIVED: MESSAGE starts at its VALUE 2, the ADD makes it 3 (14.9.2), and the receiving
      *> buffer keeps its VALUE because no message is moved into it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3794MSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG-TAG   USAGE MESSAGE-TAG.
       01 MSG-BODY  PIC X(8)  VALUE "BODY".
       01 MSG-LEN   PIC 9(4)  VALUE 0.
       01 MESSAGE   PIC 9     VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM MSG-TAG GIVING MSG-BODY MSG-LEN
               CONTINUE AFTER MESSAGE RECEIVED
           END-RECEIVE
           RECEIVE MSG-TAG GIVING MSG-BODY MSG-LEN
               CONTINUE MESSAGE RECEIVED
           END-RECEIVE
           RECEIVE MSG-TAG GIVING MSG-BODY MSG-LEN
               CONTINUE AFTER MESSAGE SECONDS
           END-RECEIVE
           RECEIVE MSG-TAG GIVING MSG-BODY MSG-LEN
               CONTINUE MESSAGE + 1
           END-RECEIVE
           ADD 1 TO MESSAGE
           DISPLAY "MESSAGE=" MESSAGE
           DISPLAY "BODY=" MSG-BODY
           GOBACK.
       END PROGRAM PB3794MSG.
      *>--- test
      *> id: pb5527-receive-into-numeric-message-characters
      *> rules: [GR-14.9.31.4-1, GR-14.9.31.4-3]
      *> accept: [2023]
      *> files: [pb5527-receive-into-numeric-message-characters-server.cbl]
      *> portable: unverified
      *> main: yes
      *> servers: {Balance: pb5527-receive-into-numeric-message-characters-server.cbl}
      *>---
      *> kb/Work PB5527. 14.9.31.4 GR1b: "The content of identifier-1 is the content of the message" (cite.py --check 14.9.31.4 GR1b -> OK),
      *> the sender's storage positions verbatim. The server replies the four characters AB34; the requestor receives them into the
      *> elementary numeric display item K-NUM (PIC 9(4) VALUE 1234), so K-NUM holds the characters AB34 and DISPLAY shows them. A native
      *> numeric carrier parses digits only and printed 0034. GR3: data-name-2 holds the length, 4.
      *> EXPECTED VALUES, DERIVED: "GOT AB34 LEN=0004".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5527C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(4) VALUE "ACCT".
       01 WS-TAG   USAGE MESSAGE-TAG.
       01 K-NUM    PIC 9(4) VALUE 1234.
       01 WS-LEN   PIC 9(4) VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO "BALANCE" FROM WS-MSG RETURNING WS-TAG
           END-SEND.
           RECEIVE WS-TAG GIVING K-NUM WS-LEN
           END-RECEIVE.
           DISPLAY "GOT " K-NUM " LEN=" WS-LEN.
           STOP RUN.
      *>--- test
      *> id: pb3568-receive-undefined-in-exception-phrase
      *> rules: [GR-14.9.31.4-5]
      *> portable: unverified
      *>---
      *> The imperative statement of an ON EXCEPTION phrase is source that must compile even when the declined
      *> facility never runs it: DISPLAY NOSUCH-MSG names nothing. Expected: COBOL1639.
      *> ISO §2023:14.9.31.4 GR5 a) - "If the ON EXCEPTION phrase is specified in the RECEIVE statement, control is
      *> transferred to imperative-statement-1." - a statement the standard makes reachable is a statement.
      *>   cite.py: OK  §2023:14.9.31.4 GR5  (General rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAG USAGE MESSAGE-TAG.
       01 WS-BUF PIC X(4).
       01 WS-LEN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM WS-TAG GIVING WS-BUF WS-LEN
               ON EXCEPTION DISPLAY NOSUCH-MSG
           END-RECEIVE.
           STOP RUN.
