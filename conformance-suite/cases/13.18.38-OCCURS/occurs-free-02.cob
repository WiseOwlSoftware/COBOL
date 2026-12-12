*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: dyn_capacity_bounds
*> rules: [GR-13.18.38.4-17, SR-14.9.39.3-30]
*> accept: [2014]
*> portable: unverified
*>---
      *> OCCURS DYNAMIC — the TO clause is the EXPECTED capacity, NOT a hard cap (increment 2, D9; ISO 8.5.1.9.1:
      *> "The TO phrase of the OCCURS clause may be used to specify an upper value for the current capacity of a
      *> dynamic table, which may be exceeded with a nonfatal exception"). With runtime checking OFF (the default),
      *> SET past TO continues and the current capacity becomes the requested value. (EC-BOUND-OVERFLOW is the
      *> checking-ON observation of "current exceeds expected" — a later increment.)
      *>
      *> ⛔ THE AMOUNT IS arithmetic-expression-4, NOT integer-1, AND THAT IS THE WHOLE POINT (kb/Work PB458).
      *> 14.9.39.2 Format 14 writes the amount as a choice, { integer-1 | arithmetic-expression-4 }, and 5.5 rule 1
      *> makes integer-n "a fixed-point integer literal". 14.9.39.3 SR30 is a SYNTAX rule over the literal arm
      *> alone — "Integer-1 shall be nonnegative and, if TO is specified, integer-1 shall be not less than the
      *> minimum capacity defined in the corresponding OCCURS clause and not greater than the expected capacity,
      *> if specified" — so `SET WS-CAP TO 9` over `TO 4` is a program the standard requires the compiler to
      *> REJECT, and this golden used to pin it as accepted (with a literal) while asserting a run-time rule.
      *> Written through a data item the statement is conforming and the run-time behaviour 8.5.1.9.1 describes is
      *> what is actually measured. The literal arm's refusal is pinned by
      *> conformance:cases/14.9.39-SET/pb458-set-capacity-literal-below-minimum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-CAP-BOUNDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED       PIC ZZZ9.
       01 WS-REQ   PIC 9(2) VALUE 9.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-CAP TO WS-REQ.
           MOVE WS-CAP TO ED.
           DISPLAY "OVER=[" ED "]".
           GOBACK.
END PROGRAM DYN-CAP-BOUNDS.
*>--- test
*> id: dyn_initialized
*> rules: [GR-13.18.38.4-18, GR-14.6.2.3.2-L2.6]
*> accept: [2014]
*> portable: unverified
*>---
      *> OCCURS DYNAMIC INITIALIZED with a GROUP element (increment 3, data-model D9; ISO 8.5.1.9.5). Every occurrence
      *> -- those opened at FROM and any grown later -- is seeded with the one-occurrence element image (the group's
      *> VALUE clauses). A subscripted element read/write crosses the RefSending/RefReceiving accessor then the group
      *> field tail. FROM 3: occ 1 and 3 keep their seeded VALUEs; occ 2 is overwritten.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-INITIALIZED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-ROW OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 3 INITIALIZED.
             10 WS-NAME PIC X(4) VALUE "----".
             10 WS-QTY  PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO WS-NAME OF WS-ROW (2).
           MOVE 99 TO WS-QTY OF WS-ROW (2).
           DISPLAY "R1=[" WS-NAME OF WS-ROW (1) "][" WS-QTY OF WS-ROW (1) "]".
           DISPLAY "R2=[" WS-NAME OF WS-ROW (2) "][" WS-QTY OF WS-ROW (2) "]".
           DISPLAY "R3=[" WS-NAME OF WS-ROW (3) "][" WS-QTY OF WS-ROW (3) "]".
           GOBACK.
END PROGRAM DYN-INITIALIZED.
*>--- test
*> id: pb459_set_index_range_ec
*> rules: [GR-13.18.38.4-2, GR-14.9.39.4-2, GR-14.9.39.4-4, DOC-A.1-128]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB459 - the EDITION leg: EC-RANGE-INDEX and the SET amount guards are not a 2023 feature.
      *>
      *> ISO 13.18.38.4 GR2 and 14.9.39.4 GR2 a) 1. / GR3 / GR4 a) are unchanged text across 2002, 2014 and
      *> 2023; the exception-condition mechanism itself (and with it >>TURN, 7.3.25) is what arrives in 2002.
      *> So a 2002 program that turns EC-RANGE-INDEX checking on must see exactly what its 2023 twin
      *> (2023/pb459_set_index_amount_ec.cob) sees - that is the whole point of listing it here rather than
      *> assuming the behaviour travels. At --std 85 there is no >>TURN and no exception condition, so the
      *> lenient half is what remains; 85/pb459_set_index_overflow_unchanged.cob pins that leg.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> RANGE=      SET IX TO 1 then UP BY 9223372036854775800 leaves IX at 9223372036854775801, inside the
      *>             implementor index range (13.18.38.4 GR2; docs/CONFORMANCE.md 7 DOC-A.1-128 documents it as
      *>             the signed 64-bit interval). UP BY 100 would make it 9223372036854775901, outside it, so
      *>             GR4 a) sets EC-RANGE-INDEX; Table 13 makes it Fatal, the declarative runs and RESUME AT
      *>             NEXT STATEMENT (14.9.33) continues. FUNCTION EXCEPTION-STATUS returns the name in a
      *>             31-character alphanumeric field, space-padded.
      *> AFTER=      GR4 a)'s other two consequents: "the execution of the SET statement is unsuccessful, and
      *>             the content of the receiving operand is unchanged" => +9223372036854775801.
      *>
      *>   RANGE=EC-RANGE-INDEX
      *>   AFTER=+9223372036854775801
      *> (the status line padded to 31 characters)
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB459SETIX02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC 9(2) OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC S9(19) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HRANGE SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       HRANGE-P.
           DISPLAY "RANGE=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET IX TO 1.
           SET IX UP BY 9223372036854775800.
           SET IX UP BY 100.
           SET N TO IX.
           DISPLAY "AFTER=" N.
           GOBACK.
END PROGRAM PB459SETIX02.
*>--- test
*> id: pb846_sort_table_occurs_keys
*> rules: [GR-13.18.38.4-3, SR-14.9.40.3-15, GR-14.9.40.4-18, GR-14.9.40.4-19, GR-14.9.40.4-21, GR-14.9.40.4-22]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:14.9.40 SORT Format 2 (table) with the KEY phrase OMITTED. kb/Work PB846.
      *>
      *> §2023:14.9.40.2 — the printed Format 2 (folio 746, RENDERED) BRACKETS the KEY phrase, where Format 1 braces it.
      *> §2023:14.9.40.3 SR15 — "The KEY phrase may be omitted only if the description of the table referenced by
      *>   data-name-2 contains a KEY phrase."
      *> §2023:14.9.40.4 GR21 — "If the KEY phrase is not specified, the sequence is determined by the KEY phrase in the
      *>   data description entry of the table referenced by data-name-2."
      *> §2023:13.18.38.4 GR3 — the OCCURS KEY data-names are "specified in descending order of significance", and each
      *>   carries its own ASCENDING/DESCENDING (§2023:14.9.40.4 GR1's transitivity is the same shape).
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   S=12345         TA (one ASCENDING key TK) loaded 3 1 5 2 4; GR21 sorts on TK ascending.
      *>   M=B1B2B3A1A2A3  TB's OCCURS KEY is DESCENDING KA then ASCENDING KB: KA is the MAJOR key (listed first,
      *>                   GR3), so every B precedes every A; within equal KA, KB ascends. Elements are loaded
      *>                   (KB,KA) = 1A 2B 3A 1B 2A 3B and displayed KA then KB.
      *>   X=A3A2A1B3B2B1  The same table sorted with the statement's OWN key phrase (GR2 — the arm GR21 does not
      *>                   replace): ASCENDING KA, DESCENDING KB. The table's KEY phrase plays no part.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB846ST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA.
          05 TAE OCCURS 5 ASCENDING KEY IS TK INDEXED BY IX.
             10 TK PIC 9.
       01 TB.
          05 TBE OCCURS 6 DESCENDING KEY IS KA ASCENDING KEY IS KB.
             10 KB PIC 9.
             10 KA PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "31524" TO TA
           SORT TAE
           DISPLAY "S=" TK(1) TK(2) TK(3) TK(4) TK(5)
           MOVE "1A2B3A1B2A3B" TO TB
           SORT TBE
           DISPLAY "M=" KA(1) KB(1) KA(2) KB(2) KA(3) KB(3)
                   KA(4) KB(4) KA(5) KB(5) KA(6) KB(6)
           SORT TBE ON ASCENDING KEY KA DESCENDING KEY KB
           DISPLAY "X=" KA(1) KB(1) KA(2) KB(2) KA(3) KB(3)
                   KA(4) KB(4) KA(5) KB(5) KA(6) KB(6)
           GOBACK.
END PROGRAM PB846ST.
*>--- test
*> id: ec_bound_odo_below_min
*> rules: [GR-13.18.38.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.38.4 GR7: "At the time the subject of entry is referenced … the value of the data item
      *> referenced by data-name-1 shall fall within the bounds from integer-1 through integer-2. If the value
      *> of the data item does not fall within the specified bounds, the EC-BOUND-ODO exception condition is
      *> set to exist." BOTH ends are bounds — this golden exercises the LOWER one.
      *>
      *> N is 1 against OCCURS 2 TO 5, so the control value is below integer-1. Until this fix the runtime
      *> extent computation clamped with a hardcoded floor of 0 and never saw integer-1 at all, so a
      *> below-minimum DEPENDING value was silent at every checking state; integer-1 is now carried from the
      *> OCCURS spec through the Place and into the extent call. Table 13: Fatal, so RESUME AT NEXT STATEMENT
      *> keeps the run unit alive. GR7's closing sentence — content beyond the count is undefined — is what
      *> makes the checking-OFF clamp a conforming implementor choice.
      >>TURN EC-BOUND-ODO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECODOMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9 VALUE 1.
          05 T PIC X OCCURS 2 TO 5 TIMES DEPENDING ON N.
       01 IMG PIC X(6) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE G TO IMG.
           DISPLAY "AFTER".
           GOBACK.
END PROGRAM ECODOMIN.
*>--- test
*> id: pb5605-fd-second-record-odo-bound-2023
*> rules: [GR-13.18.38.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB5605 - EC-BOUND-ODO AT A REFERENCE THROUGH THE SECOND RECORD OF AN FD.
      *> RULE (2023): "If the value of the data item does not fall within the specified bounds, the EC-BOUND-ODO exception condition is set to exist"
      *>   cite.py --check "§2023:13.18.38.4 GR7" "If the value of the data item does not fall within the specified bounds, the EC-BOUND-ODO"
      *> The second level-01 entry of an FD implicitly redefines the first's area (§2023:13.18.33.4 GR3, --check validated:
      *> "Multiple level 1 entries subordinate to a FD or SD entry represent implicit redefinitions of the same area"),
      *> so a reference to its table element is made through a window onto the shared storage; GR7's bound test of
      *> data-name-1 is owed there as at every other reference. >>TURN is COBOL-2002 (§2023:7.3.25); the refusal at 85
      *> is pinned by pb5605-fd-second-record-odo-bound-below-2002 (COBOL0900).
      *>
      *> WHY EACH LEG CAN FAIL (before PB5605 the window carried no bound test, so legs 1 and 2 raised nothing):
      *>   1  N = 7 (> integer-2 5): DISPLAY UX(1), UX SUBORDINATE to the subject U      -> RAISED EC-BOUND-ODO
      *>   2  N = 1 (< integer-1 2): MOVE "Z" TO U(1), the SUBJECT itself, a store       -> RAISED EC-BOUND-ODO
      *>   3  N = 3 (in bounds): DISPLAY UX(2) -> B, no condition: a bound test, not a raise on every reference.
      *>   4  CNT = 02.
       >>TURN EC-BOUND-ODO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5605F23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5605.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1 PIC X(11).
       01 R2.
          05 H PIC X.
          05 U OCCURS 2 TO 5 DEPENDING ON N.
             10 UX PIC X.
             10 UE PIC 9.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 5.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
       D1P.
           ADD 1 TO CNT
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "HA1B2C3D4E5" TO R2
           MOVE 7 TO N
           DISPLAY "1 " UX(1)
           MOVE 1 TO N
           MOVE "Z" TO U(1)
           MOVE 3 TO N
           DISPLAY "3 " UX(2)
           DISPLAY "4 CNT=" CNT
           GOBACK.
END PROGRAM PB5605F23.
*>--- test
*> id: w70c-pb1268-turn-bound-odo-below-2002
*> rules: [GR-13.18.38.4-7]
*> portable: unverified
*>---
      *> kb/Work PB1268 — THE EDITION FLOOR OF §2023:13.18.38.4 GR7's EC-BOUND-ODO AT AN ELEMENT REFERENCE.
      *>   cite.py --check 13.18.38.4 "If the value of the data item does not fall within the specified bounds, the
      *>     EC-BOUND-ODO exception condition is set to exist" -> OK §2023:13.18.38.4 GR7
      *> The rule's observable consequence is the exception condition, and a program can request that it be
      *> checked only from COBOL-2002 onward: the >>TURN directive (§2023:7.3.25) is a 2002 introduction, so at --std 85
      *> the version-conformance pass rejects it (COBOL0900). The OCCURS DEPENDING table and its subscripted
      *> reference are legal COBOL-85; delete the first line and it compiles at 85. The positive half is
      *> 2002/w70c_pb1268_ec_bound_odo_element_reference.
       >>TURN EC-BOUND-ODO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W70CN85O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 3.
       01 G.
          05 T PIC X OCCURS 2 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABC" TO G
           DISPLAY T(1)
           STOP RUN.
*>--- test
*> id: w70c_pb1268_ec_bound_odo_element_reference
*> rules: [GR-13.18.38.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1268 — EC-BOUND-ODO AT EVERY REFERENCE §2023:13.18.38.4 GR7 NAMES: the subject of the entry, an item
      *> subordinate to it, and an item superordinate to it.
      *>
      *> THE RULE, --check validated:
      *>   cite.py --check 13.18.38.4 "If the value of the data item does not fall within the specified bounds, the
      *>     EC-BOUND-ODO exception condition is set to exist" -> OK §2023:13.18.38.4 GR7 — whose first sentence reads "At
      *>     the time the subject of entry is referenced or any data item subordinate or superordinate to the
      *>     subject of entry is referenced, the value of the data item referenced by data-name-1 shall fall within
      *>     the bounds from integer-1 through integer-2".
      *> >>TURN is COBOL-2002 (§2023:7.3.25); negative/w70c-pb1268-turn-bound-odo-below-2002 pins its refusal at 85.
      *>
      *> WHY EACH LEG CAN FAIL (the pre-PB1268 build raised only for the superordinate group, leg 2):
      *>   1  N = 7 (> integer-2 5): DISPLAY TX(1), TX SUBORDINATE to the subject T  -> RAISED EC-BOUND-ODO
      *>   2  N = 7: MOVE G TO IMG, G SUPERORDINATE to T                            -> RAISED EC-BOUND-ODO
      *>   3  N = 1 (< integer-1 2): MOVE "Z" TO T(1), the SUBJECT itself              -> RAISED EC-BOUND-ODO
      *>   4  N = 3 (in bounds): DISPLAY TX(2) -> B, no condition — the check is a bound test, not a raise on
      *>      every reference.
      *>   5  CNT = 03.
       >>TURN EC-BOUND-ODO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W70CPB1268.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 5.
       01 G.
          05 H PIC X.
          05 T OCCURS 2 TO 5 DEPENDING ON N.
             10 TX PIC X.
             10 TE PIC 9.
       01 IMG PIC X(40).
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
       D1P.
           ADD 1 TO CNT
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "HA1B2C3D4E5" TO G
           MOVE 7 TO N
           DISPLAY "1 " TX(1)
           MOVE G TO IMG
           MOVE 1 TO N
           MOVE "Z" TO T(1)
           MOVE 3 TO N
           DISPLAY "4 " TX(2)
           DISPLAY "5 CNT=" CNT
           GOBACK.
END PROGRAM W70CPB1268.
*>--- test
*> id: pb202_odo_refmod_national_group
*> rules: [GR-13.18.38.4-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB202 - the NATIONAL-channel twin of 85/pb202_odo_refmod_group_direction. A national group
      *> reference-modified is operated on in national positions (8.4.3.3.4 GR5a), and ISO 1989:2023 13.18.38.4
      *> GR8b applies unchanged: as a SENDING operand a depending-inside group uses only its current extent, as a
      *> RECEIVING operand "the maximum length of the group will be used".
      *>   R1 = cddd   N(4:) at count 2: 1 + 2 x 3 = 7 national positions, from position 4 to the end.
      *> RECEIVING N(2:9) at count 2 writes positions 2-10 of the 16-position maximum; 11-16 (fff ggg) are outside
      *> the unique data item and unmodified:
      *>   R2 = 5XYZXYZXYZfffggg
      *> Before the fix R2 lost positions 11-16 (the splice base was read at the current extent and the
      *> maximum-length store wrote the short image back over the whole group).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB202ODORMNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N GROUP-USAGE NATIONAL.
          05 NM PIC 9 USAGE NATIONAL VALUE 5.
          05 NT OCCURS 1 TO 5 TIMES DEPENDING ON NM PIC N(3).
       PROCEDURE DIVISION.
       P1.
           MOVE N"ccc" TO NT (1)  MOVE N"ddd" TO NT (2)
           MOVE N"eee" TO NT (3)  MOVE N"fff" TO NT (4)
           MOVE N"ggg" TO NT (5)
           MOVE 2 TO NM
           DISPLAY "R1=" N (4:)
           MOVE N"XYZXYZXYZ" TO N (2:9)
           MOVE 5 TO NM
           DISPLAY "R2=" N
           GOBACK.
END PROGRAM PB202ODORMNAT.
*>--- test
*> id: pb943_group_sender_conversions
*> rules: [GR-13.18.38.4-8, GR-14.9.25.4-2, GR-14.9.25.4-3, GR-14.9.25.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB943 + PB944 - HOW A GROUP SENDER IS CONVERTED WHEN THE RECEIVER IS NOT ALPHANUMERIC.
      *> Every expected line below is derived from the rule text (or a named implementor determination),
      *> never from a run.
      *>
      *> ISO 14.9.25.4 GR1 - "If identifier-1 is a zero-length item, it is as if literal-1 were specified as a
      *>   zero-length literal." GR2 - "If literal-1 is an alphanumeric or national zero-length literal and the
      *>   receiving operand is other than a dynamic-length elementary item, literal-1 is treated as if it were
      *>   the figurative constant SPACE." GR3 - the same for a boolean zero-length literal and ZERO.
      *>   GR2/GR3 name a SET of receivers - every one but a dynamic-length elementary item - so the zero-length
      *>   legs below use national, edited and boolean receivers, not only the numeric ones PB425/PB896 cover.
      *> ISO 8.5.4 item 1 - a group containing only an occurs-depending table at zero occurrences is a
      *>   zero-length item; 13.18.38.4 GR8 a) - otherwise only the CURRENT extent of the table is sent.
      *> ISO 13.18.29.4 GR3 - a group with no GROUP-USAGE clause is an ALPHANUMERIC group, whatever its
      *>   leaves; GR1 b) / GR2 b) - a GROUP-USAGE BIT / NATIONAL group is treated as an elementary boolean /
      *>   national item of PICTURE 1(m) / N(m).
      *> ISO 14.9.25.4 GR4 - a move that is not elementary is "an alphanumeric to alphanumeric elementary move,
      *>   except that there is no conversion of data from one form of internal representation to another".
      *> ISO 14.9.25.4 GR6 a) - "If the sending item is of class boolean, its boolean value shall be moved";
      *>   GR6 d) 3 - a national sender to a numeric receiver "is treated as if it were an unsigned integer".
      *> IMPLEMENTOR DETERMINATIONS USED: D-N1 (docs/CONFORMANCE.md A.1-33) - a national position is two bytes,
      *>   UTF-16BE, in storage (13.18.60.4 GR8); D-B2 - SPACE against a boolean receiver is the boolean zero.
      *>
      *> EDITION: --std 2002, where USAGE NATIONAL, USAGE BIT and GROUP-USAGE were introduced.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC:
      *>
      *> L1NAT=YES   N = 0: NG (an ALPHANUMERIC group of one national table) is zero-length; GR1+GR2 store
      *>             SPACE, so the PIC N(4) receiver holds four national spaces. (Measured before: the ODO
      *>             extent was computed in characters against a byte image, so half the maximum image -
      *>             NUL, space, NUL, space - was sent.)
      *> L1ALN=YES   The same statement into PIC X(4): four spaces.
      *> L2IMG=YES   N = 2: the current extent is 2 national positions = 4 bytes (D-N1), sent as GR4's
      *>             uninterpreted image X"00410042" and space-filled to 8 (14.6.8).
      *> L3AED=[  /  ] N = 0: AG is zero-length; GR2's SPACE into PIC XX/XX is an ELEMENTARY move and is
      *>             edited (GR6), so the insertion '/' survives. A group move would not edit.
      *> L3BIT=[000] The same SPACE into PIC 1(3) USAGE BIT: D-B2's boolean zero.
      *> L4A0=[000]  BG is a GROUP-USAGE BIT group; at N = 0 it is a zero-length BOOLEAN item, so GR3
      *>             substitutes ZERO, repeated over PIC X(3).
      *> L4N0=YES    ...and over PIC N(3): three national zeros.
      *> L4A1=[1  ]  N = 1 and BE(1) = B"1": an elementary boolean move of its one boolean value (GR6 a)),
      *>             left-justified and space-filled (14.6.8).
      *> L5NUM=012   NG2 is a GROUP-USAGE NATIONAL group holding N"12": GR6 d) 3 decodes its two national
      *>             positions as the unsigned integer 12 (never its four UTF-16BE bytes).
      *> L5NED=YES   N = 0: GR2's SPACE into PIC NN/NN is edited: national space, space, '/', space, space.
      *> L6BIT=[010] N = 2, AG = "AB": GR4 moves the byte X"41" into the one-byte area of PIC 1(3) USAGE BIT
      *>             without conversion; its first three bits are 0 1 0.
      *> L6NAT=YES   ...and into PIC N(2) (four bytes): 41 42 20 20 - no conversion, so the area holds the
      *>             national characters U+4142 U+2020 (D-N1), not "AB" widened.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB943GRPCNV02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N               PIC 9 VALUE 0.
       01 NG.
          05 NE           PIC N USAGE NATIONAL OCCURS 0 TO 4 DEPENDING ON N.
       01 AG.
          05 AE           PIC X OCCURS 0 TO 4 DEPENDING ON N.
       01 BG GROUP-USAGE BIT.
          05 BE           PIC 1 OCCURS 0 TO 8 DEPENDING ON N.
       01 NG2 GROUP-USAGE NATIONAL.
          05 NE2          PIC N OCCURS 0 TO 4 DEPENDING ON N.
       01 R-NAT           PIC N(4) VALUE N"ZZZZ".
       01 R-ALN           PIC X(4) VALUE "ZZZZ".
       01 R-X8            PIC X(8).
       01 R-AED           PIC XX/XX VALUE "ZZ/ZZ".
       01 R-BIT           PIC 1(3) USAGE BIT VALUE B"111".
       01 R-A3            PIC X(3) VALUE "QQQ".
       01 R-N3            PIC N(3) VALUE N"QQQ".
       01 R-NUM           PIC 9(3) VALUE 777.
       01 R-NED           PIC NN/NN.
       01 R-N2            PIC N(2).
       PROCEDURE DIVISION.
      *> ---- L1: a zero-length alphanumeric group of national leaves
           MOVE 0 TO N
           MOVE NG TO R-NAT
           MOVE NG TO R-ALN
           IF R-NAT = SPACES DISPLAY "L1NAT=YES" ELSE DISPLAY "L1NAT=NO"
           END-IF
           IF R-ALN = SPACES DISPLAY "L1ALN=YES" ELSE DISPLAY "L1ALN=NO"
           END-IF
      *> ---- L2: its current extent, in bytes
           MOVE 2 TO N
           MOVE N"A" TO NE(1)
           MOVE N"B" TO NE(2)
           MOVE NG TO R-X8
           IF R-X8 = X"0041004220202020" DISPLAY "L2IMG=YES"
           ELSE DISPLAY "L2IMG=NO" END-IF
      *> ---- L3: a zero-length group into an edited and a boolean receiver
           MOVE 0 TO N
           MOVE AG TO R-AED
           MOVE AG TO R-BIT
           DISPLAY "L3AED=[" R-AED "]"
           DISPLAY "L3BIT=[" R-BIT "]"
      *> ---- L4: a bit group, zero-length and not
           MOVE AG TO R-A3
           MOVE BG TO R-A3
           MOVE BG TO R-N3
           DISPLAY "L4A0=[" R-A3 "]"
           IF R-N3 = N"000" DISPLAY "L4N0=YES" ELSE DISPLAY "L4N0=NO"
           END-IF
           MOVE 1 TO N
           MOVE B"1" TO BE(1)
           MOVE BG TO R-A3
           DISPLAY "L4A1=[" R-A3 "]"
      *> ---- L5: a national group into numeric and national-edited
           MOVE 2 TO N
           MOVE N"1" TO NE2(1)
           MOVE N"2" TO NE2(2)
           MOVE NG2 TO R-NUM
           DISPLAY "L5NUM=" R-NUM
           MOVE 0 TO N
           MOVE NG2 TO R-NED
           IF R-NED = N"  /  " DISPLAY "L5NED=YES" ELSE DISPLAY "L5NED=NO"
           END-IF
      *> ---- L6: GR4's group move into a bit and a national receiver
           MOVE 2 TO N
           MOVE "A" TO AE(1)
           MOVE "B" TO AE(2)
           MOVE AG TO R-BIT
           MOVE AG TO R-N2
           DISPLAY "L6BIT=[" R-BIT "]"
           IF R-N2 = NX"41422020" DISPLAY "L6NAT=YES"
           ELSE DISPLAY "L6NAT=NO" END-IF
           GOBACK.
END PROGRAM PB943GRPCNV02.
*>--- test
*> id: pb1260-occurs-at-level-01
*> rules: [SR-13.18.38.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1260 - ISO 13.18.38.3 SR1 a): "The OCCURS clause shall
      *>   not be specified in a data description entry that: a) Has a
      *>   level-number of 01, 66, 77, or 88". A is a level-01 entry that
      *>   carries OCCURS, which compiled as a table before the
      *>   clause-placement table's NotAtLevel row (COBOL2404). The
      *>   rule has no version proviso, so it is refused at all four
      *>   editions; the legal spelling puts the table under a group.
      *> cite.py --check 13.18.38.3 "Has a level-number of 01, 66, 77,
      *>   or 88" -> OK  13.18.38.3 1) a)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1260L1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X OCCURS 3.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
*>--- test
*> id: pb1260-occurs-at-level-77
*> rules: [SR-13.18.38.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1260 - ISO 13.18.38.3 SR1 a): "The OCCURS clause shall
      *>   not be specified in a data description entry that: a) Has a
      *>   level-number of 01, 66, 77, or 88". A is a level-77 entry that
      *>   carries OCCURS (level 77 is a distinct level-number from 01 in
      *>   the sentence), refused COBOL2404 at all four editions.
      *> cite.py --check 13.18.38.3 "Has a level-number of 01, 66, 77,
      *>   or 88" -> OK  13.18.38.3 1) a)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1260L77.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 A PIC X OCCURS 3.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
