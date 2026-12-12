      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c20-capacity-register-add-receiver
      *> rules: [SR-13.18.38.3-32, GR-13.18.38.4-15]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.3 SR32 / §2023:13.18.38.4 GR15 — the CAPACITY
      *> register data-name-3 used as an arithmetic resultant.
      *> "32) Data-name-3 shall not be referenced as a receiving item,
      *>   except as the operand of a variable-table format SET
      *>   statement."
      *>   OK  §2023:13.18.38.3 SR32  (Syntax rules)
      *> "15) ... Data-name-3 shall not be referenced as a receiving
      *>   operand."
      *>   OK  §2023:13.18.38.4 GR15  (General rules)
      *> ADD 1 TO T-CAP names T-CAP as the ADD receiving item (its
      *> resultant identifier).
      *> The statement is not a SET statement, so the exception does
      *> not apply and the source shall be rejected: COBOL1523,
      *> whose meaning is exactly this violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 T-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN T-CAP
                 FROM 2 TO 9.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO T-CAP.
           STOP RUN.
      *>--- test
      *> id: l1c20-capacity-register-move-receiver
      *> rules: [SR-13.18.38.3-32, GR-13.18.38.4-15]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.3 SR32 / §2023:13.18.38.4 GR15 — the CAPACITY
      *> register data-name-3 used as a MOVE receiving operand.
      *> "32) Data-name-3 shall not be referenced as a receiving item,
      *>   except as the operand of a variable-table format SET
      *>   statement."
      *>   OK  §2023:13.18.38.3 SR32  (Syntax rules)
      *> "15) ... Data-name-3 shall not be referenced as a receiving
      *>   operand."
      *>   OK  §2023:13.18.38.4 GR15  (General rules)
      *> MOVE 4 TO T-CAP names T-CAP as the MOVE receiving item.
      *> The statement is not a SET statement, so the exception does
      *> not apply and the source shall be rejected: COBOL1523,
      *> whose meaning is exactly this violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 T-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN T-CAP
                 FROM 2 TO 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 4 TO T-CAP.
           STOP RUN.
      *>--- test
      *> id: l1c20-capacity-register-perform-varying
      *> rules: [SR-13.18.38.3-32, GR-13.18.38.4-15]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.3 SR32 / §2023:13.18.38.4 GR15 — the CAPACITY
      *> register data-name-3 used as a PERFORM VARYING identifier.
      *> "32) Data-name-3 shall not be referenced as a receiving item,
      *>   except as the operand of a variable-table format SET
      *>   statement."
      *>   OK  §2023:13.18.38.3 SR32  (Syntax rules)
      *> "15) ... Data-name-3 shall not be referenced as a receiving
      *>   operand."
      *>   OK  §2023:13.18.38.4 GR15  (General rules)
      *> PERFORM VARYING T-CAP ... stores into T-CAP (the VARYING
      *> identifier is set and augmented, §2023:14.9.27.4).
      *> The statement is not a SET statement, so the exception does
      *> not apply and the source shall be rejected: COBOL1523,
      *> whose meaning is exactly this violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 T-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN T-CAP
                 FROM 2 TO 9.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING T-CAP FROM 1 BY 1 UNTIL T-CAP > 3
               CONTINUE
           END-PERFORM.
           STOP RUN.
      *>--- test
      *> id: l1c20_capacity_register_set_and_read
      *> rules: [SR-13.18.38.3-32, GR-13.18.38.4-15]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.4 GR15 / §2023:13.18.38.3 SR32 — the CAPACITY
      *> register holds the current capacity; SET Format 14 is the one
      *> statement that may name it as a receiving item.
      *>
      *> THE RULES.
      *> §2023:13.18.38.4 GR15: "Data-name-3 defines a numeric data item
      *>   that contains the current capacity of the associated
      *>   table. Data-name-3 shall not be referenced as a receiving
      *>   operand."
      *>   OK  §2023:13.18.38.4 GR15  (General rules)
      *> §2023:13.18.38.3 SR32: "Data-name-3 shall not be referenced as a
      *>   receiving item, except as the operand of a variable-table
      *>   format SET statement."
      *>   OK  §2023:13.18.38.3 SR32  (Syntax rules)
      *> §2023:14.9.39.3 SR29: SET Format 14 "Data-name-2 shall reference a
      *>   data item defined in the CAPACITY phrase of a
      *>   dynamic-capacity-table format OCCURS clause."
      *>   OK  §2023:14.9.39.3 SR29  (Syntax rules)
      *> §2023:14.9.39.4 GR30a "If TO is specified, the new capacity is
      *>   specified by integer-1 or arithmetic-expression-4." b) UP:
      *>   "adding integer-1 or the value of arithmetic-expression-4
      *>   to the current capacity" c) DOWN: "subtracting ..."
      *>   OK  §2023:14.9.39.4 GR30  (General rules)  [a), b), c)]
      *> §2023:8.5.1.9.1: "The current capacity of a dynamic-capacity table
      *>   may be initialized explicitly in the FROM phrase"
      *>   OK  §2023:8.5.1.9.1 (General), the paragraph after item 3)
      *> §2023:8.5.1.9.3: a receiving reference whose subscript exceeds the
      *>   current capacity: "a new element is automatically created
      *>   and the capacity of the table is increased to the value
      *>   given by the subscript"
      *>   OK  §2023:8.5.1.9.3   (Implicit changes in capacity)
      *> The register is only ever a SENDING operand here (MOVE source,
      *> relation operand) except as SET Format 14's data-name-2.
      *> The negatives l1c20-capacity-register-{move-receiver,
      *> add-receiver,perform-varying} pin SR32's refusal half.
      *>
      *> DERIVATION (expected capacity TO 9 is never exceeded, so no
      *> EC-BOUND-SET; D is PIC 99, so each capacity shows 2 digits).
      *> CAP0=02   FROM 2 initializes the current capacity to 2.
      *> CAP1=04   MOVE to T-E (4): subscript 4 > 2, capacity -> 4.
      *> CAP2=06   SET T-CAP TO 6: GR30 a), new capacity 6.
      *> CAP3=08   SET T-CAP UP BY 2: GR30 b), 6 + 2 = 8.
      *> CAP4=03   SET T-CAP DOWN BY 5: GR30 c), 8 - 5 = 3.
      *> CAP5=05   SET T-CAP TO W + 1 (W = 4): GR30 a) with an
      *>           arithmetic-expression-4, 4 + 1 = 5.
      *> EQ5       the register compares equal to 5 in a relation.
      *> E1=123    element 1 (set first) survives every capacity
      *>           change: only occurrences above the new capacity
      *>           are deleted (§2023:8.5.1.9.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D       PIC 99.
       01 W       PIC 9 VALUE 4.
       01 T.
          05 T-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN T-CAP
                 FROM 2 TO 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 123 TO T-E (1).
           MOVE T-CAP TO D.
           DISPLAY "CAP0=" D.
           MOVE 7 TO T-E (4).
           MOVE T-CAP TO D.
           DISPLAY "CAP1=" D.
           SET T-CAP TO 6.
           MOVE T-CAP TO D.
           DISPLAY "CAP2=" D.
           SET T-CAP UP BY 2.
           MOVE T-CAP TO D.
           DISPLAY "CAP3=" D.
           SET T-CAP DOWN BY 5.
           MOVE T-CAP TO D.
           DISPLAY "CAP4=" D.
           SET T-CAP TO W + 1.
           MOVE T-CAP TO D.
           DISPLAY "CAP5=" D.
           IF T-CAP = 5
               DISPLAY "EQ5"
           ELSE
               DISPLAY "NE5"
           END-IF.
           DISPLAY "E1=" T-E (1).
           GOBACK.
       END PROGRAM L1C20F.
      *>--- test
      *> id: pb5192_occurs_between_key_and_subject_2002
      *> rules: [SR-13.18.38.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5192 - from COBOL-2002 an entry with an OCCURS clause may stand
      *> between the subject and its key as long as it is not a group in the
      *> key's hierarchy (§2002:F.2, item 84: "An entry between a data description
      *> entry that contains an OCCURS clause and the entry describing a data item
      *> referenced in the KEY phrase of the OCCURS may itself contain an OCCURS
      *> clause, as long as it is not a group item in the hierarchy of the data
      *> item referenced in the KEY phrase", cite.py --check OK). S below is an
      *> elementary table beside the key K, so SEARCH ALL is legal. At COBOL-85
      *> §1985:VI.5.8.3 SR12 bars "any entry that contains an OCCURS clause"
      *> there (pb5192-occurs-between-subject-and-key-1985).
      *> DERIVATION: the three elements are AA1, BB2, CC3 with keys 1, 2, 3
      *> ascending; K (I) = 2 holds for I = 2, whose S (2, 1) is "B": the
      *> program displays FOUND B.
      *> Fails if: the table is refused at 2002, 2014 or 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5192OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY I.
               10  S PIC X OCCURS 2 TIMES.
               10  K PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE "AA1BB2CC3" TO T.
           SEARCH ALL E
               AT END DISPLAY "NOT FOUND"
               WHEN K (I) = 2 DISPLAY "FOUND " S (I, 1).
           GOBACK.
       END PROGRAM PB5192OK.
      *>--- test
      *> id: pb1263_occurs_key_items_admitted
      *> rules: [SR-13.18.38.3-4, SR-13.18.38.3-6, 1985-SR-VI.5.8.3-11]
      *> accept: [85]
      *>---
      *> kb/Work PB1263 - the KEY data-names ISO 13.18.38.3 ADMITS, beside the four it refuses
      *> (SR4 / SR6 / SR8 / SR9; the negatives pb1263-occurs-key-*). Admitted here: a group key
      *> G that is subordinate to the table through no OCCURS group (SR4 bites only on a group
      *> that contains an OCCURS clause), a second key K2 beside a sibling table W (SR6 bites
      *> only on the KEY item's own entry), and the subject itself as its own key (SR6: "except
      *> when data-name-2 is the subject of the entry"). Both SEARCH ALLs find their element:
      *> T is ascending on G ("1", "2", "3" - K2 is B at the match), E is descending (9, 5, 1 -
      *> the WHEN value 1 is element 3). Fails if any admitted key is refused, or a search misses.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1263OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 T OCCURS 3 ASCENDING KEY G K2 INDEXED BY IX.
               10 G.
                   15 K1 PIC 9.
               10 K2 PIC X.
               10 W  PIC X OCCURS 2.
       01 S.
           05 E PIC 9 OCCURS 3 DESCENDING KEY E INDEXED BY EX.
       01  E-E1 PIC X.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE "1A..2B..3C.." TO R
           SEARCH ALL T AT END DISPLAY "NONE"
               WHEN G (IX) = "2" DISPLAY "FOUND " K2 (IX)
           END-SEARCH
           MOVE 9 TO E (1) MOVE 5 TO E (2) MOVE 1 TO E (3)
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN E (EX) = 1
               MOVE E (EX) TO E-E1
               DISPLAY "FOUND " E-E1
           END-SEARCH
           EXIT PROGRAM.
       END PROGRAM PB1263OK.
