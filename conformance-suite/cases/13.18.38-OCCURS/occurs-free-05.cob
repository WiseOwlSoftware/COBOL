*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1264-capacity-register-named-like-a-paragraph
*> rules: [SR-13.18.38.3-30]
*> portable: unverified
*>---
      *> kb/Work PB1264 - ISO 13.18.38.3 SR30: "Data-name-3 shall not be
      *>   defined elsewhere in the source element" - and 8.3.2.2: a given
      *>   user-defined word "may be used as only one type of user-defined
      *>   word". CAPS is a PARAGRAPH-NAME in the procedure division, which
      *>   the procedure-division binder declares AFTER the data division:
      *>   the second declaration, the paragraph's, is the one refused,
      *>   COBOL2692.
      *> cite.py --check 13.18.38.3 "Data-name-3 shall not be defined
      *>   elsewhere in the source element" -> OK  13.18.38.3 30)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1264P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN CAPS.
       PROCEDURE DIVISION.
       CAPS.
           STOP RUN.
*>--- test
*> id: pb1264-capacity-register-named-like-a-section
*> rules: [SR-13.18.38.3-30]
*> portable: unverified
*>---
      *> kb/Work PB1264 - ISO 13.18.38.3 SR30: "Data-name-3 shall not be
      *>   defined elsewhere in the source element" - and 8.3.2.2: a given
      *>   user-defined word "may be used as only one type of user-defined
      *>   word". CAPS is a SECTION-NAME in the procedure division (the
      *>   sibling of the paragraph case: both are declared by the
      *>   procedure-division binder after the data division), refused
      *>   COBOL2692.
      *> cite.py --check 13.18.38.3 "Data-name-3 shall not be defined
      *>   elsewhere in the source element" -> OK  13.18.38.3 30)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1264S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 T PIC X OCCURS DYNAMIC CAPACITY IN CAPS.
       PROCEDURE DIVISION.
       CAPS SECTION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: pb457-capacity-register-under-table
*> rules: [SR-13.18.38.3-30, SR-14.9.39.3-29]
*> portable: unverified
*>---
      *> kb/Work PB457 - the CAPACITY register of a dynamic-capacity table that is itself subordinate to a
      *> table. DEFINING the nested table is legal (ISO 8.5.1.9.1 item 3: a dynamic-capacity table "may be
      *> nested in any combination to the same number of levels as a fixed-capacity table"), and naming its
      *> register is legal, but no REFERENCE to that register is writable: ISO 13.18.38.3 SR30 places
      *> data-name-3 "at the same level as the entry containing the OCCURS clause" - inside OUT-E - so ISO
      *> 8.4.2.3.3 SR3/SR5 require one subscript per enclosing OCCURS clause while ISO 13.18.38.3 SR31 forbids
      *> subscripting data-name-3 at all. The definition is accepted; only the reference is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB457-CAP-NEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T0.
          05 OUT-E OCCURS 3 TIMES.
             10 IN-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN C2 FROM 1 TO 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET C2 TO 4.
           STOP RUN.
*>--- test
*> id: pb885-capacity-subscripted
*> rules: [SR-13.18.38.3-31]
*> portable: unverified
*>---
      *> A CAPACITY IN OPERAND SHALL NOT BE SUBSCRIPTED (kb/Work PB885's sibling sweep).
      *> ISO/IEC 1989:2023 §2023:13.18.38.3 SR31: "Data-name-3 shall not be subscripted." The capture was the
      *> whole reference's text, so CAPACITY IN CAP3 (1) silently DEFINED a register spelled CAP3(1); it is
      *> now the ONE data-name-n screen (COBOL2024). OCCURS DYNAMIC is COBOL-2014, so 1985 and 2002
      *> reject it earlier, under the edition gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB885CPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T3.
          05 E3 PIC X OCCURS DYNAMIC CAPACITY IN CAP3 (1).
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1262-constant-record-occurs-dynamic
*> rules: [SR-13.18.38.3-33]
*> portable: unverified
*>---
      *> kb/Work PB1262 - SR33 - a dynamic-capacity table (OCCURS DYNAMIC) subordinate to a CONSTANT RECORD.
      *>   cite.py --check 13.18.38.3 "The dynamic-capacity-table format of the OCCURS clause shall not be specified in any data item described with the CONSTANT RECORD clause" -> OK
      *> COBOL1549 (constant-record-rule). The positive twin is conformance/2002/pb1262_constant_record_fixed_table.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1262N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
          05 T PIC X OCCURS DYNAMIC FROM 2 VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY C.
           STOP RUN.
*>--- test
*> id: pb1263-occurs-key-under-nested-table
*> rules: [SR-13.18.38.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1263 - ISO 13.18.38.3 SR4: "If data-name-2 is subordinate to an alphanumeric group
      *> item ... that is subordinate to the entry containing the OCCURS clause, that group item shall
      *> not contain an OCCURS clause." K sits under G, a group of T that OCCURS 2, so K has two
      *> values per element of T and no single order. Contrast pb1263_occurs_key_items_admitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1263N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T OCCURS 3 ASCENDING KEY K INDEXED BY IX.
               10 G OCCURS 2.
                   15 K PIC 9.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb1263-occurs-key-is-table
*> rules: [SR-13.18.38.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1263 - ISO 13.18.38.3 SR6: "The data item identified by data-name-2 shall not
      *> contain an OCCURS clause except when data-name-2 is the subject of the entry." K is not the
      *> subject T and its own entry OCCURS 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1263N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T OCCURS 3 ASCENDING KEY K INDEXED BY IX.
               10 K PIC 9 OCCURS 2.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: display-index-name
*> rules: [SR-13.18.38.3-7]
*> portable: unverified
*>---
      *> kb/Work R16 (ledger F11) - an index-name is not an identifier (ISO 8.4.3.1.2) and DISPLAY is
      *> none of 13.18.38.3 r7's five index-name contexts. This compiled clean and aborted at RUN time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R16NEGD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 TE OCCURS 3 TIMES INDEXED BY IX.
             10 TK PIC X(3).
       PROCEDURE DIVISION.
           SET IX TO 1.
           DISPLAY "SRCH=" IX.
           STOP RUN.
*>--- test
*> id: pb1266-index-name-in-add-and-call
*> rules: [SR-13.18.38.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1266 - ISO 13.18.38.3 SR7: "Index-name-1 may be
      *>   specified only in the following contexts" - a subscript,
      *>   PERFORM / SEARCH VARYING, SET and a relation condition. ADD's
      *>   receiver and a CALL USING operand are not among them, so both
      *>   below are refused - and the diagnostic says WHY (COBOL1637,
      *>   the category error DISPLAY / MOVE / COMPUTE already draw), where
      *>   it used to say COBOL1639 "'IX' is not defined" about a name
      *>   INDEXED BY declared.
      *> cite.py --check 13.18.38.3 "Index-name-1 may be specified only in
      *>   the following contexts" -> OK  13.18.38.3 7)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1266A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
           ADD 1 TO IX
           CALL "NOSUCH" USING IX
           STOP RUN.
*>--- test
*> id: message-tag-refused-occurs-key
*> rules: [SR-13.18.38.3-8]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - 13.18.38.3 SR8: "The KEY phrase shall not be specified for a data item of class boolean,
      *> message-tag, object, or pointer." (cite.py --check 13.18.38.3 OK, SR 8.) K is a message tag under the table element
      *> E of a strongly-typed table (the placement 13.18.60.3 SR14 permits), named by ASCENDING KEY. The twin of
      *> pb1263-occurs-key-boolean for the message-tag class.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTOCCKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RT IS TYPEDEF STRONG.
          05 E OCCURS 3 ASCENDING KEY K INDEXED BY IX.
             10 K USAGE MESSAGE-TAG.
       01 R TYPE RT.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM MTOCCKEY.
*>--- test
*> id: pb1263-occurs-key-boolean
*> rules: [SR-13.18.38.3-8]
*> portable: unverified
*>---
      *> kb/Work PB1263 - ISO 13.18.38.3 SR8: "The KEY phrase shall not be specified for a data item
      *> of class boolean, message-tag, object, or pointer." K is PIC 1, class boolean (the boolean
      *> PICTURE symbol 1 arrived in COBOL 2002, so 85 has no such item to refuse).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1263N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T OCCURS 3 ASCENDING KEY K INDEXED BY IX.
               10 K PIC 1.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
*>--- test
*> id: pb1263-occurs-key-variable-length-group
*> rules: [SR-13.18.38.3-9]
*> portable: unverified
*>---
      *> kb/Work PB1263 - ISO 13.18.38.3 SR9: "Data-name-2 shall not reference a variable-length
      *> group", which ISO 8.5.1.12.1 defines as "a group item whose data description has at least
      *> one dynamic-length elementary item or dynamic-capacity table as a subordinate item". G holds
      *> the DYNAMIC LENGTH item D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1263N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T OCCURS 3 ASCENDING KEY G INDEXED BY IX.
               10 G.
                   15 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
