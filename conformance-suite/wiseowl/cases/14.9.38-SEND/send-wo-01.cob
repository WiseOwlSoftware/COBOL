      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4090-send-returning-and-raising
      *> rules: [FMT-14.9.38.2]
      *> portable: unverified
      *>---
      *> SEND TO SRVNAME FROM WS-MSG RETURNING WS-REPLY RAISING LAST EXCEPTION. Expected: COBOL5488.
      *> ISO 14.9.38.2 prints RETURNING data-name-1 in Format 1 (to-message-server) alone and the RAISING phrase
      *> in Format 2 (message-server-response) alone, and 5.2.1 writes the words, phrases and operands of a
      *> statement "in the sequence given in the general format": a statement is written in ONE format, so one
      *> that carries a phrase of each is in neither.
      *>   cite.py: OK  14.9.38.2  OK  5.2.1  (General)
      *> The grammar keeps the two tails optional in one rule, so before kb/Work PB4090 this compiled.
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4090N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "MSG".
       01 WS-REPLY PIC X(8) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO SRVNAME FROM WS-MSG
               RETURNING WS-REPLY
               RAISING LAST EXCEPTION
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4700-send-returning-undefined
      *> rules: [FMT-14.9.38.2]
      *> portable: unverified
      *>---
      *> SEND TO "SRV" FROM WS-MSG RETURNING NOSUCH-TAG - data-name-1 (the message tag) names nothing. Expected: COBOL1639.
      *> ISO §2023:8.4.2.1: "a statement shall contain a reference that uniquely identifies that resource" - the operand is
      *> printed by the §2023:14.9.38.2 general format, so it is read like any identifier (kb/Work PB4700, PB3594).
      *>   cite.py: OK  §2023:8.4.2.1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4700S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO "SRV" FROM WS-MSG RETURNING NOSUCH-TAG
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4090-send-literal-with-raising
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-1]
      *> portable: unverified
      *>---
      *> SEND "SRV" FROM WS-MSG RAISING LAST EXCEPTION. Expected: COBOL5488.
      *> ISO 14.9.38.2 prints literal-1 as an operand of Format 1 (to-message-server) alone - Format 2
      *> (message-server-response) prints "TO data-name-2" - and the RAISING phrase in Format 2 alone, so a
      *> literal-1 operand with a RAISING phrase is a statement in neither format (5.2.1).
      *>   cite.py: OK  14.9.38.2  OK  5.2.1  (General)
      *> Before kb/Work PB4090 the RAISING phrase was never compared with the operand, and the statement drew only
      *> the missing-RETURNING screen of its Format 1 half.
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4090N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "MSG".
       PROCEDURE DIVISION.
       MAIN-P.
           SEND "SRV" FROM WS-MSG
               RAISING LAST EXCEPTION
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4743-send-syntax-rules-accepted
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-1, SR-14.9.38.3-3, SR-14.9.38.3-4]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> The legal side of SEND's syntax rules (ISO 14.9.38.3), each leg a statement the screens must NOT refuse:
      *>   SR1  literal-1 is an alphanumeric literal (leg 1) or a national literal (leg 2).
      *>   SR3  identifier-1 and its subordinates carry none of the forbidden clauses: REC-IN (an OCCURS DEPENDING ON
      *>        whose object CNT lies within it) and REC-CONST, a CONSTANT RECORD, which SEND's list does not name
      *>        (RECEIVE's does, because it writes identifier-1; SEND only reads it).
      *>   SR4  data-name-1 and data-name-2 are message-tag data items: MT and MT2, USAGE MESSAGE-TAG.
      *>        Also legal: a constant-name standing for such a literal (13.10.3 SR2 and 13.10.4 GR1: as if the literal were written, leg 5), a
      *>        figurative constant (8.3.3.6.3 SR1, leg 6) and a function-identifier as identifier-1 (8.4.3.1.2 Format 1, leg 7).
      *>   leg 3  Format 2 with RAISING EXCEPTION exception-name-1, leg 4 with RAISING LAST.
      *>   cite.py: OK  14.9.38.3 1)  OK  14.9.38.3 3)  OK  14.9.38.3 4)  OK  14.9.38.2
      *> SEND is the asynchronous messaging facility (Annex A.3 item 4). No run unit serves the names sent to (leg 1, 2, 5, 6, 7:
      *> EC-MCS-NO-SERVER, 14.9.38.4 GR5) and MT2 is NULL (legs 3, 4: EC-MCS-NO-REQUESTER, GR7), so every SEND is unsuccessful.
      *> EXPECTED VALUES, DERIVED: both tags stay NULL (13.18.63.4 GR4; 14.9.38.4 GR6 sets MT only when a server run unit takes
      *> the message).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT        USAGE MESSAGE-TAG.
       01 MT2       USAGE MESSAGE-TAG.
       01 K-SRV     CONSTANT AS "SRV3".
       01 REC-IN.
          05 CNT    PIC 9 VALUE 3.
          05 ITEMS  PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01 REC-CONST CONSTANT RECORD.
          05 CC     PIC X(8) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO "SRV1" FROM REC-IN RETURNING MT
           END-SEND.
           SEND TO N"SRV2" FROM REC-CONST RETURNING MT
           END-SEND.
           SEND TO MT2 FROM REC-IN RAISING EXCEPTION EC-MCS-INVALID-TAG
           END-SEND.
           SEND TO MT2 FROM REC-CONST RAISING LAST
           END-SEND.
           SEND TO K-SRV FROM REC-IN RETURNING MT
           END-SEND.
           SEND TO SPACE FROM REC-IN RETURNING MT
           END-SEND.
           SEND TO "SRV4" FROM FUNCTION UPPER-CASE("x") RETURNING MT
           END-SEND.
           IF MT = NULL DISPLAY "MT=NULL" END-IF.
           IF MT2 = NULL DISPLAY "MT2=NULL" END-IF.
           GOBACK.
       END PROGRAM PB4743S1.
      *>--- test
      *> id: pb4090-send-format1-server-name-returning
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> A Format 1 SEND (to-message-server) whose TO operand is a message-server-name-1, with its RETURNING phrase.
      *> ISO 14.9.38.2 Format 1 prints "SEND TO { literal-1 / message-server-name-1 } FROM identifier-1" and then
      *> "RETURNING data-name-1" without brackets, and 14.9.38.3 SR2 says "Message-server-name-1 is the name of a
      *> message server run unit" - a processor-defined name, declared in no data division.
      *>   cite.py: OK  14.9.38.3 2)  (Syntax rules)  OK  14.9.38.2  (General formats)
      *> Each leg fails if the binder resolves the TO name as a data name, which would refuse legal source (kb/Work
      *> PB4090): SRVNAME and SRVTWO are declared nowhere, and a server name is no data item, so neither is an error.
      *>   leg 1  SEND TO message-server-name-1 FROM identifier-1 RETURNING data-name-1;
      *>   leg 2  the same with the optional word TO omitted (14.9.38.2 prints TO without an underline, 5.2.3).
      *> SEND is the asynchronous messaging facility (Annex A.3 item 4). No run unit serves the names sent to, so each SEND is
      *> EC-MCS-NO-SERVER and unsuccessful (14.9.38.4 GR5). EXPECTED VALUES, DERIVED: nothing is received, so WS-REPLY stays NULL
      *> (14.9.38.4 GR6 sets the tag only when a server run unit takes the message) and the two tests of WS-REPLY find it NULL, as
      *> it began.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4090F1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "HELLO".
       01 WS-REPLY USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO SRVNAME FROM WS-MSG RETURNING WS-REPLY
           END-SEND.
           IF WS-REPLY = NULL DISPLAY "LEG1=NULL" END-IF.
           SEND SRVTWO FROM WS-MSG RETURNING WS-REPLY
           END-SEND.
           IF WS-REPLY = NULL DISPLAY "LEG2=NULL" END-IF.
           GOBACK.
       END PROGRAM PB4090F1.
      *>--- test
      *> id: pb4090-send-server-name-returning-omitted
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-2]
      *> portable: unverified
      *>---
      *> SEND TO SRVNAME FROM WS-MSG END-SEND with no RETURNING phrase. Expected: COBOL1850.
      *> ISO 14.9.38.2 Format 1 (to-message-server) prints "SEND TO { literal-1 / message-server-name-1 } FROM
      *> identifier-1" and then "RETURNING data-name-1" underlined and WITHOUT brackets (PDF page 756, printed folio
      *> 726); Format 2 prints "TO data-name-2" and no RETURNING. SRVNAME is declared nowhere and is no
      *> message-tag data item (14.9.38.3 SR4), so it is message-server-name-1 (SR2) and the statement is Format 1,
      *> whose RETURNING phrase is required: only brackets make a portion omissible (5.2.6.2).
      *>   cite.py: OK  14.9.38.2  OK  14.9.38.3 2)  OK  5.2.6.2 (Brackets)
      *> Before kb/Work PB4090 only a literal-1 operand was known to be Format 1, so this statement compiled.
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4090N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "MSG".
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO SRVNAME FROM WS-MSG
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4118-send-names-and-identifiers-accepted
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> The legal forms next to the refused shapes of PB4118: a qualified data-name-2, a subscripted identifier-1.
      *> Three legs, each a statement the new screen must NOT refuse:
      *>   leg 1  SEND TO FLD OF GRP-B FROM WS-MSG - a QUALIFIED TO name is data-name-2 (Format 2), which 8.4.2.2.2 Format 1
      *>          lets carry OF/IN qualifiers; Format 2 prints no RETURNING (14.9.38.2), so none is needed;
      *>   leg 2  SEND TO SRV FROM TBL(2) RETURNING WS-REPLY - identifier-1 (FROM) is an identifier and may be subscripted;
      *>   leg 3  RECEIVE FROM WS-TAG GIVING TBL(3) WS-LEN - identifier-1 (GIVING) may be subscripted too.
      *> EXPECTED VALUES, DERIVED: no run unit serves SRV, so the SENDs are EC-MCS-NO-SERVER (14.9.38.4 GR5) and the RECEIVE of the NULL tag
      *> is EC-MCS-NO-REQUESTER (D-MCS-NR), all unsuccessful and storing nothing: the tags stay NULL and the items keep their VALUE
      *> clauses; the three DISPLAYs print what the program started with.
      *>   cite.py: OK  14.9.38.2  OK  8.4.2.2.2  OK  14.9.31.2
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4); each statement reads its operands
      *> (kb/Work PB3568, PB4118).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4118A1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "HELLO".
       01 WS-REPLY USAGE MESSAGE-TAG.
       01 WS-TAG   USAGE MESSAGE-TAG.
       01 WS-LEN   PIC 9(4) VALUE 0.
       01 TAG-REC TYPEDEF STRONG.
          05 FLD   USAGE MESSAGE-TAG.
       01 GRP-B TYPE TAG-REC.
       01 GRP.
          05 TBL   PIC X(8) OCCURS 3 VALUE "TBL".
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO FLD OF GRP-B FROM WS-MSG
           END-SEND.
           IF FLD OF GRP-B = NULL DISPLAY "LEG1=NULL" END-IF.
           SEND TO SRV FROM TBL(2) RETURNING WS-REPLY
           END-SEND.
           IF WS-REPLY = NULL DISPLAY "LEG2=NULL" END-IF.
           RECEIVE FROM WS-TAG GIVING TBL(3) WS-LEN
           END-RECEIVE.
           DISPLAY "LEG3=" TBL(3) WS-LEN.
           GOBACK.
       END PROGRAM PB4118A1.
      *>--- test
      *> id: pb4118-send-to-qualified-with-returning
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-2]
      *> portable: unverified
      *>---
      *> SEND TO FLD OF GRP-B FROM WS-MSG RETURNING WS-REPLY. Expected: COBOL5488 (a qualified TO name is Format 2's,
      *> and RETURNING is Format 1's).
      *> A message-server-name-1 is a bare name (14.9.38.3 SR2), so a TO operand written with a qualifier (OF or IN,
      *> 8.4.2.2.2 Format 1) can only be Format 2's data-name-2, which 14.9.38.2 prints without RETURNING. Format 2's
      *> data-name-2 is a data reference like any other, and 8.4.2.1 requires that "a statement shall contain a
      *> reference that uniquely identifies" the resource (kb/Work PB4118; before it the qualified name was taken for a
      *> server name and never resolved).
      *>   cite.py: OK  14.9.38.3 2)  OK  14.9.38.2  OK  8.4.2.2.2
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4118N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "HELLO".
       01 WS-REPLY PIC X(8) VALUE "NONE".
       01 GRP-B.
          05 FLD   PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO FLD OF GRP-B FROM WS-MSG RETURNING WS-REPLY
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4118-send-to-reference-modified
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-2]
      *> portable: unverified
      *>---
      *> SEND TO WS-REPLY(1:2) FROM WS-MSG RETURNING WS-REPLY. Expected: COBOL2024 (a reference-modified TO operand).
      *> ISO 14.9.38.2 prints the operand after TO as message-server-name-1 (Format 1; 14.9.38.3 SR2 "is the name of
      *> a message server run unit") or data-name-2 (Format 2): a NAME in both. A name carries no subscript (8.4.2.3.1:
      *> subscripts select an element of a table, which an identifier does), no reference modification (8.4.3.3.3 NOTE)
      *> and is no special register (8.4.3.1.2 Formats 10 and 11 are identifiers). The grammar parses all of them in the
      *> one dataReference position; the binder used to take any operand that is no message-tag item for a server name
      *> without asking how it was written (kb/Work PB4118).
      *>   cite.py: OK  14.9.38.3 2)  OK  8.4.2.3.1  OK  8.4.3.3.3 5)  OK  8.4.3.1.2
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4118N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "HELLO".
       01 WS-REPLY PIC X(8) VALUE "NONE".
       01 GRP.
          05 TBL   PIC X(8) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO WS-REPLY(1:2) FROM WS-MSG RETURNING WS-REPLY
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4118-send-to-special-register
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-2]
      *> portable: unverified
      *>---
      *> SEND TO LINE-COUNTER FROM WS-MSG RETURNING WS-REPLY. Expected: COBOL2024 (a special register after TO).
      *> ISO 14.9.38.2 prints the operand after TO as message-server-name-1 (Format 1; 14.9.38.3 SR2 "is the name of
      *> a message server run unit") or data-name-2 (Format 2): a NAME in both. A name carries no subscript (8.4.2.3.1:
      *> subscripts select an element of a table, which an identifier does), no reference modification (8.4.3.3.3 NOTE)
      *> and is no special register (8.4.3.1.2 Formats 10 and 11 are identifiers). The grammar parses all of them in the
      *> one dataReference position; the binder used to take any operand that is no message-tag item for a server name
      *> without asking how it was written (kb/Work PB4118).
      *>   cite.py: OK  14.9.38.3 2)  OK  8.4.2.3.1  OK  8.4.3.3.3 5)  OK  8.4.3.1.2
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4118N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "HELLO".
       01 WS-REPLY PIC X(8) VALUE "NONE".
       01 GRP.
          05 TBL   PIC X(8) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO LINE-COUNTER FROM WS-MSG RETURNING WS-REPLY
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4118-send-to-subscripted
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-2]
      *> portable: unverified
      *>---
      *> SEND TO TBL(1) FROM WS-MSG RETURNING WS-REPLY. Expected: COBOL2024 (a subscripted TO operand).
      *> ISO 14.9.38.2 prints the operand after TO as message-server-name-1 (Format 1; 14.9.38.3 SR2 "is the name of
      *> a message server run unit") or data-name-2 (Format 2): a NAME in both. A name carries no subscript (8.4.2.3.1:
      *> subscripts select an element of a table, which an identifier does), no reference modification (8.4.3.3.3 NOTE)
      *> and is no special register (8.4.3.1.2 Formats 10 and 11 are identifiers). The grammar parses all of them in the
      *> one dataReference position; the binder used to take any operand that is no message-tag item for a server name
      *> without asking how it was written (kb/Work PB4118).
      *>   cite.py: OK  14.9.38.3 2)  OK  8.4.2.3.1  OK  8.4.3.3.3 5)  OK  8.4.3.1.2
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4118N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG   PIC X(8) VALUE "HELLO".
       01 WS-REPLY PIC X(8) VALUE "NONE".
       01 GRP.
          05 TBL   PIC X(8) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO TBL(1) FROM WS-MSG RETURNING WS-REPLY
           END-SEND.
           STOP RUN.
      *>--- test
      *> id: pb4090-send-format2-undefined-data-name
      *> rules: [FMT-14.9.38.2, SR-14.9.38.3-4]
      *> portable: unverified
      *>---
      *> SEND TO NOSUCH-TAG FROM WS-MSG RAISING LAST EXCEPTION. Expected: COBOL1639.
      *> ISO 14.9.38.2 prints the RAISING phrase in Format 2 (message-server-response) alone, and Format 2's TO
      *> operand is data-name-2, which 14.9.38.3 SR4 makes "the name of a message-tag data item". A Format 1 TO
      *> name is a message-server-name-1, declared nowhere (SR2), and is not resolved; but a statement that writes
      *> RAISING is Format 2, its TO name is a data name, and 8.4.2.1 requires that "a statement shall contain a
      *> reference that uniquely identifies" the resource - NOSUCH-TAG identifies none.
      *>   cite.py: OK  14.9.38.3 4)  OK  14.9.38.3 2)  OK  14.9.38.2
      *> Before kb/Work PB4090 the TO operand was never resolved, in either format, so the name compiled.
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4090N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(8) VALUE "MSG".
       PROCEDURE DIVISION.
       MAIN-P.
           SEND TO NOSUCH-TAG FROM WS-MSG
               RAISING LAST EXCEPTION
           END-SEND.
           STOP RUN.
