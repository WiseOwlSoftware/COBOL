      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4090-send-message-tag-with-returning
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-4]
      *> portable: unverified
      *>---
      *> SEND TO WS-TAG FROM WS-MSG RETURNING WS-REPLY, WS-TAG being a message-tag data item. Expected: COBOL5488.
      *> ISO 14.9.38.3 SR4: "Data-name-1 and data-name-2 shall be the name of a message-tag data item", and
      *> 14.9.38.2 prints a message-tag data-name-2 as Format 2's (message-server-response) TO operand and
      *> RETURNING as Format 1's alone, so a TO name that IS a message-tag data item with a RETURNING phrase is a
      *> statement in neither format (5.2.1).
      *>   cite.py: OK  14.9.38.3 4)  OK  14.9.38.2  OK  5.2.1  (General)
      *> The WS-TAG entry is a message-tag item (kb/Work PB4740); the SEND statement's own verdict is
      *> the one this case expects. SendFormatClassificationTests pins that a message-tag TO name draws neither
      *> COBOL1850 nor COBOL5488 when the phrases agree with it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4090N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "MSG".
       01 WS-REPLY PIC X(8) VALUE "NONE".
       01 WS-TAG   USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO WS-TAG FROM WS-MSG
               RETURNING WS-REPLY
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4118-send-returning-subscripted
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-4]
      *> portable: unverified
      *>---
      *> SEND TO SRV FROM WS-MSG RETURNING TBL(1). Expected: COBOL2024 (RETURNING prints data-name-1, a name).
      *> ISO 14.9.38.2 prints its operands (here RETURNING's data-name-1, after TO) as message-server-name-1 (Format 1; 14.9.38.3 SR2 "is the name of
      *> a message server run unit") or data-name-2 (Format 2): a NAME in both. A name carries no subscript (8.4.2.3.1:
      *> subscripts select an element of a table, which an identifier does), no reference modification (8.4.3.3.3 NOTE)
      *> and is no special register (8.4.3.1.2 Formats 10 and 11 are identifiers). The grammar parses all of them in the
      *> one dataReference position; the binder used to take any operand that is no message-tag item for a server name
      *> without asking how it was written (kb/Work PB4118).
      *>   cite.py: OK  14.9.38.2  OK  8.4.2.3.1  OK  8.4.3.3.3 5)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4118N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "HELLO".
       01 WS-REPLY PIC X(8) VALUE "NONE".
       01 GRP.
          05 TBL   PIC X(8) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO SRV FROM WS-MSG RETURNING TBL(1)
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4118-send-to-qualified-undefined
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-4]
      *> portable: unverified
      *>---
      *> SEND TO NOSUCH OF GRP-B FROM WS-MSG. Expected: COBOL1639 (GRP-B has no NOSUCH).
      *> A message-server-name-1 is a bare name (14.9.38.3 SR2), so a TO operand written with a qualifier (OF or IN,
      *> 8.4.2.2.2 Format 1) can only be Format 2's data-name-2, which 14.9.38.2 prints without RETURNING. Format 2's
      *> data-name-2 is a data reference like any other, and 8.4.2.1 requires that "a statement shall contain a
      *> reference that uniquely identifies" the resource (kb/Work PB4118; before it the qualified name was taken for a
      *> server name and never resolved).
      *>   cite.py: OK  14.9.38.3 2)  OK  14.9.38.2  OK  8.4.2.2.2
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4118N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "HELLO".
       01 WS-REPLY PIC X(8) VALUE "NONE".
       01 GRP-B.
          05 FLD   PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO NOSUCH OF GRP-B FROM WS-MSG
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4745-send-served-by-a-concurrent-run-unit
      *> rules: [GR-14.9.38.4-4, GR-14.9.38.4-6, GR-14.9.31.4-1, GR-14.9.31.4-3]
      *> accept: [2023]
      *> files: [pb4745-balance-server.cbl]
      *> portable: unverified
      *> main: yes
      *> servers: {Balance: pb4745-balance-server.cbl}
      *>---
      *> A requestor and the message server it addresses, two run units (DESIGN-message-control.md section 0 Q9: the servers field starts the
      *> declared unit, before the test, as a concurrent run unit serving the name, in the test's own MCS directory).
      *> 14.9.38.4 GR4: "A message is sent to the run unit identified by the content of literal-1 or message-server-name-1", and the SEND
      *> "suspends execution until the message is received by the server run unit" (cite.py --check 14.9.38.4 -> OK 4) ).
      *> 14.9.38.4 GR6: when the SEND is successful data-name-1 holds the message tag that identifies the server run unit and the message sent
      *> (cite.py --check 14.9.38.4 -> OK 6) ). 14.9.31.4 GR1: the RECEIVE receives a message from a server run unit
      *> (cite.py --check 14.9.31.4 -> OK 1) ), and GR3: data-name-2 contains the length, in alphanumeric characters, of the message received
      *> (cite.py --check 14.9.31.4 -> OK 3) ).
      *> The server is named Balance in the header and is addressed here as "BALANCE": a server name is compared with trailing spaces removed
      *> and without regard to case (DESIGN-message-control.md section 0 Q3, implementor-defined where the standard names it only as
      *> message-server-name-1, 14.9.38.3 SR2).
      *> EXPECTED VALUES, DERIVED. The SEND completes only once the server has received the 8-position message, so the tag is set (not NULL)
      *> and "SENT" is displayed after it. The server answers "BAL=0100" (8 positions), so the RECEIVE from the server tag returns it
      *> in WS-BUF with data-name-2 = 8, and the second line is "GOT BAL=0100 LEN=0008".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4745C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "ACCT-042".
       01 WS-TAG   USAGE MESSAGE-TAG.
       01 WS-BUF   PIC X(8) VALUE SPACES.
       01 WS-LEN   PIC 9(4) VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO "BALANCE" FROM WS-MSG RETURNING WS-TAG
           END-SEND.
           IF WS-TAG NOT = NULL DISPLAY "SENT" END-IF.
           RECEIVE WS-TAG GIVING WS-BUF WS-LEN
           END-RECEIVE.
           DISPLAY "GOT " WS-BUF " LEN=" WS-LEN.
           STOP RUN.
      *>--- test
      *> id: pb3568-send-unknown-raising-name
      *> rules: [GR-14.9.38.4-8]
      *> portable: unverified
      *>---
      *> SEND TO WS-TAG FROM WS-MSG RAISING EXCEPTION EC-NOSUCH - exception-name-1 is a WRITTEN exception-name, and
      *> EC-NOSUCH is none of section 14.6.13.1 (and no EC-USER- name). Expected: COBOL0711, the diagnostic every
      *> written exception-name gets.
      *> ISO §2023:14.9.38.2 Format 2 prints "RAISING { EXCEPTION exception-name-1 | LAST EXCEPTION }".
      *>   cite.py: OK  §2023:14.9.38.4 GR8  (General rules)  "exception-name-1 or the name of the last exception raised"
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAG USAGE MESSAGE-TAG.
       01 WS-MSG PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO WS-TAG FROM WS-MSG RAISING EXCEPTION EC-NOSUCH
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4743-send-constant-numeric
      *> rules: [SR-14.9.38.3-1]
      *> portable: unverified
      *>---
      *> SEND TO K-NUM FROM WS-MSG RETURNING MT, K-NUM being a numeric constant-name (CONSTANT AS 5). Expected: COBOL6265.
      *> ISO 13.10.3 SR2: constant-name-1 "may be used anywhere that a format specifies a literal of the class and category
      *> of constant-name-1", and 13.10.4 GR1 makes the effect "as if literal-1 ... were written": the statement is
      *> SEND TO 5, whose literal-1 is numeric. 14.9.38.3 SR1: "Literal-1 shall be an alphanumeric or national literal."
      *>   cite.py: OK  13.10.3 2)  OK  13.10.4 1)  OK  14.9.38.3 1)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 K-NUM   CONSTANT AS 5.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO K-NUM FROM WS-MSG RETURNING MT
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4743-send-literal-numeric
      *> rules: [SR-14.9.38.3-1]
      *> portable: unverified
      *>---
      *> SEND TO 5 FROM WS-MSG RETURNING MT. Expected: COBOL6265 (literal-1 is a numeric literal).
      *> ISO 14.9.38.3 SR1: "Literal-1 shall be an alphanumeric or national literal."
      *>   cite.py: OK  14.9.38.3 1)  (Syntax rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO 5 FROM WS-MSG RETURNING MT
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb3568-send-undefined-from-operand
      *> rules: [SR-14.9.38.3-3]
      *> portable: unverified
      *>---
      *> SEND "SRV" FROM NOSUCH-OUT - identifier-1 names nothing. Expected: COBOL1639.
      *> ISO §2023:14.9.38.3 SR3 - "The data description entries of identifier-1 or any data items subordinate to it
      *> shall not contain the ANY LENGTH clause, ..." - identifier-1 has no data description entry at all.
      *>   cite.py: OK  §2023:14.9.38.3 SR3  (Syntax rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REPLY PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SEND "SRV" FROM NOSUCH-OUT RETURNING WS-REPLY
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4743-send-from-odo-object-outside
      *> rules: [SR-14.9.38.3-3]
      *> portable: unverified
      *>---
      *> SEND TO "SRV" FROM REC RETURNING MT, REC's table depending on WS-COUNT, an item OUTSIDE REC. Expected:
      *> COBOL6266. ISO 14.9.38.3 SR3: identifier-1 shall not contain "the OCCURS clause with the DEPENDING ON phrase
      *> where the depending on data item is not within identifier-1" (the message carries no count the server holds).
      *>   cite.py: OK  14.9.38.3 3)  (Syntax rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       01 WS-COUNT PIC 9 VALUE 3.
       01 REC.
          05 ITEMS PIC X OCCURS 1 TO 5 DEPENDING ON WS-COUNT.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO "SRV" FROM REC RETURNING MT
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4743-send-from-pointer-area
      *> rules: [SR-14.9.38.3-3]
      *> portable: unverified
      *>---
      *> SEND TO "SRV" FROM P RETURNING MT, P being USAGE POINTER. Expected: COBOL6266.
      *> ISO 14.9.38.3 SR3: identifier-1 "shall not contain ... the POINTER clause" (the clause list continues with the
      *> OBJECT-REFERENCE, FUNCTION-POINTER and PROGRAM-POINTER clauses, which the conformance tests pin as well).
      *>   cite.py: OK  14.9.38.3 3)  (Syntax rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       01 P       USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO "SRV" FROM P RETURNING MT
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4743-send-from-refmod-based
      *> rules: [SR-14.9.38.3-3]
      *> portable: unverified
      *>---
      *> SEND TO "SRV" FROM B(1:2) RETURNING MT, B being a BASED item. Expected: COBOL6266.
      *> ISO 8.4.3.3.4 GR5: reference modification "creates a unique data item that is a subset of the data item
      *> referenced by identifier-1", and GR6 gives it identifier-1's class, category and usage, so its data description
      *> entry is B's. 14.9.38.3 SR3: identifier-1 "shall not contain ... the BASED clause".
      *>   cite.py: OK  8.4.3.3.4 5)  OK  14.9.38.3 3)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 B       BASED PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO "SRV" FROM B(1:2) RETURNING MT
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4743-send-returning-not-message-tag
      *> rules: [SR-14.9.38.3-4]
      *> portable: unverified
      *>---
      *> SEND TO "SRV" FROM WS-MSG RETURNING WS-LEN. Expected: COBOL6265 (data-name-1 is no message-tag item).
      *> ISO 14.9.38.3 SR4: "Data-name-1 and data-name-2 shall be the name of a message-tag data item."
      *>   cite.py: OK  14.9.38.3 4)  (Syntax rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO "SRV" FROM WS-MSG RETURNING WS-LEN
           END-SEND.
           STOP RUN.
