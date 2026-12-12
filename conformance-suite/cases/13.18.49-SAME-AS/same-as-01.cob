      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c27_same_as_group_hierarchy_past_49
      *> rules: [GR-13.18.49.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.49.4 GR2 — SAME AS a group: names, hierarchy, levels
      *> > 49
      *> "If data-name-1 describes a group item: a) the subject of the
      *> entry is a group whose subordinate elements have the same
      *> names, descriptions, and hierarchy as the subordinate elements
      *> of data-name-1, b) the level-numbers of items subordinate to
      *> that group are adjusted, if necessary, to preserve the
      *> hierarchy of data-name-1, c) level-numbers in the resulting
      *> hierarchy may exceed 49."
      *> cite.py --check 13.18.49.4 "the subject of the entry is a group
      *>   whose subordinate elements have the same names, descriptions,
      *>   and hierarchy as the subordinate elements of data-name-1"
      *>   -> OK §2023:13.18.49.4 GR2a
      *> cite.py --check 13.18.49.4 "the level-numbers of items
      *>   subordinate to that group are adjusted, if necessary, to
      *>   preserve the hierarchy of data-name-1"
      *>   -> OK §2023:13.18.49.4 GR2b
      *> cite.py --check 13.18.49.4 "level-numbers in the resulting
      *>   hierarchy may exceed 49" -> OK §2023:13.18.49.4 GR2c
      *> Legality: §2023:13.18.49.3 SR7 "Data-name-1 shall reference an
      *> elementary item or a level 1 group item" (--check OK): T is a
      *> level 1 group.
      *> WHY b) AND c) ARE FORCED: the subject S is at level 48 and T
      *> has two levels below its 01 (G, then G1/G2). Preserving G > S
      *> and G1 > G needs level-numbers of at least 49 and 50; S can be
      *> written only because c) allows that.
      *>
      *> DERIVATION (S holds a copy of T: G{G1 X, G2 X}, H 99 with 88
      *> H-TEN VALUE 10):
      *>   MOVE 55 TO H OF S, then MOVE "XY" TO G OF S: G is a
      *>     2-character group holding G1 then G2 (hierarchy kept), and
      *>     H is not inside G, so H keeps 55
      *>                                       -> "G1=X G2=Y H=55"
      *>   MOVE 7 TO H OF S; SET H-TEN OF S TO TRUE: the copied 88 sets
      *>     H to 10                           -> "H=10"
      *>   H-TEN OF S is true (H = 10)         -> "H-TEN"
      *>   MOVE "AB" TO G OF T: T's items are not S's
      *>                                       -> "T-G1=A S-G1=X"
      *>   LENGTH OF S = 2 + 2 = 4 (same descriptions: X, X and 99); O
      *>   holds P, which holds only S, so LENGTH OF O = 4
      *>                                       -> "LS=04 LO=04"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 G.
             10 G1 PIC X.
             10 G2 PIC X.
          05 H PIC 99.
             88 H-TEN VALUE 10.
       01 O.
          05 P.
             48 S SAME AS T.
       01 WS-LEN PIC 99.
       01 WS-LO  PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 55 TO H OF S.
           MOVE "XY" TO G OF S.
           DISPLAY "G1=" G1 OF S " G2=" G2 OF S " H=" H OF S.
           MOVE 7 TO H OF S.
           SET H-TEN OF S TO TRUE.
           DISPLAY "H=" H OF S.
           IF H-TEN OF S
               DISPLAY "H-TEN"
           ELSE
               DISPLAY "NOT H-TEN"
           END-IF.
           MOVE "AB" TO G OF T.
           DISPLAY "T-G1=" G1 OF T " S-G1=" G1 OF S.
           MOVE FUNCTION LENGTH(S) TO WS-LEN.
           MOVE FUNCTION LENGTH(O) TO WS-LO.
           DISPLAY "LS=" WS-LEN " LO=" WS-LO.
           GOBACK.
       END PROGRAM L1C27L.
      *>--- test
      *> id: l1c27-same-as-followed-by-88
      *> rules: [SR-13.18.49.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.49.3 SR2 — a SAME AS entry followed by a level 88
      *> entry
      *> "A data description entry that specifies the SAME AS clause
      *> shall not be immediately followed by a subordinate data
      *> description entry or level 88 entry."
      *> cite.py --check 13.18.49.3 "A data description entry that
      *>   specifies the SAME AS clause shall not be immediately
      *>   followed by a subordinate data description entry or level 88
      *>   entry"
      *>   -> OK §2023:13.18.49.3 SR2
      *> THE LEVEL-88 ARM. E is elementary (SR7 and SR8 hold) and W is
      *> level 1 in working-storage; only the 88 entry under W is wrong
      *> (removing it compiles clean). The subordinate-entry arm is the
      *> twin l1c27-same-as-followed-by-subordinate. SAME AS is new in
      *> COBOL 2002 (the standard's new-features index lists it;
      *> negative/same-as-at-85 pins the 1985 refusal).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC 9 VALUE 1.
       01 W SAME AS E.
          88 W-ON VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: l1c27-same-as-followed-by-subordinate
      *> rules: [SR-13.18.49.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.49.3 SR2 — a SAME AS entry followed by a subordinate
      *> entry
      *> "A data description entry that specifies the SAME AS clause
      *> shall not be immediately followed by a subordinate data
      *> description entry or level 88 entry."
      *> cite.py --check 13.18.49.3 "A data description entry that
      *>   specifies the SAME AS clause shall not be immediately
      *>   followed by a subordinate data description entry or level 88
      *>   entry"
      *>   -> OK §2023:13.18.49.3 SR2
      *> THE SUBORDINATE-ENTRY ARM. E is a level 1 group (SR7 holds) and
      *> W is level 1 in working-storage; only the level-05 entry under
      *> W is wrong (removing it compiles clean). The level-88 arm is
      *> the twin l1c27-same-as-followed-by-88. SAME AS is new in COBOL
      *> 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E.
          05 E1 PIC X.
       01 W SAME AS E.
          05 W1 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: l1c27-same-as-type-of-enclosing-record
      *> rules: [SR-13.18.49.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.49.3 SR4 — data-name-1 has a TYPE naming the
      *> enclosing record
      *> "The description of data-name-1, including its subordinate data
      *> items, shall not contain a TYPE clause that references the
      *> record to which this entry is subordinate."
      *> cite.py --check 13.18.49.3 "shall not contain a TYPE clause
      *>   that references the record to which this entry is
      *>   subordinate"
      *>   -> OK §2023:13.18.49.3 SR4
      *> The SAME AS entry is B, subordinate to the record T (a
      *> TYPEDEF). Its data-name-1 is X, a level 1 group (SR7 holds)
      *> described by TYPE T: a TYPE clause that references T, the
      *> record B is subordinate to. This is SR4, not SR3: SR3 forbids a
      *> SAME AS that references "the subject of the entry or any group
      *> item to which this entry is subordinate" (B or T), and B's SAME
      *> AS references X. The only cycle runs through the TYPE clause.
      *> With X described as PIC X instead, the program compiles clean.
      *> Expected diagnostic: COBOL1557, the SAME AS cycle code (the
      *> catalog files it under SR3/SR4). The .err stops before the
      *> message's clause citation, which names SR3 for this SR4
      *> violation (a cosmetic mis-citation the adjudicator recorded).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 A PIC X.
          05 B SAME AS X.
       01 X TYPE T.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: l1c27-same-as-file-objref-elementary
      *> rules: [SR-13.18.49.3-6]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.49.3 SR6 — file-section SAME AS an OBJECT REFERENCE
      *> item
      *> "When the SAME AS clause is specified in the file section, the
      *> description of data-name-1, including its subordinate data
      *> items, shall not contain a data item described with a USAGE
      *> OBJECT REFERENCE clause."
      *> cite.py --check 13.18.49.3 "When the SAME AS clause is
      *>   specified in the file section, the description of
      *>   data-name-1, including its subordinate data items, shall not
      *>   contain a data item described with a USAGE OBJECT REFERENCE
      *>   clause" -> OK §2023:13.18.49.3 SR6
      *> THE ELEMENTARY ARM: data-name-1 OREF is itself the OBJECT
      *> REFERENCE item, a level-1 working-storage item (legal there;
      *> SR7 holds). The arm where the object reference is SUBORDINATE
      *> to data-name-1 is l1c27-same-as-file-objref-group. With FR
      *> described as PIC X, the program compiles clean. SAME AS is new
      *> in COBOL 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1C27J.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR SAME AS OREF.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: l1c27-same-as-file-objref-group
      *> rules: [SR-13.18.49.3-6]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.49.3 SR6 — file-section SAME AS a group holding an
      *> object reference
      *> "When the SAME AS clause is specified in the file section, the
      *> description of data-name-1, including its subordinate data
      *> items, shall not contain a data item described with a USAGE
      *> OBJECT REFERENCE clause."
      *> cite.py --check 13.18.49.3 "When the SAME AS clause is
      *>   specified in the file section, the description of
      *>   data-name-1, including its subordinate data items, shall not
      *>   contain a data item described with a USAGE OBJECT REFERENCE
      *>   clause" -> OK §2023:13.18.49.3 SR6
      *> THE SUBORDINATE ARM ("including its subordinate data items"):
      *> data-name-1 OGI is a level-1 group (SR7) of the STRONG type OG,
      *> whose subordinate OG-R is USAGE OBJECT REFERENCE (legal under a
      *> STRONG type declaration, §2023:13.18.60.3 SR14, --check OK). With FR
      *> described as PIC X, the program compiles clean. SAME AS and
      *> TYPEDEF STRONG are COBOL 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1C27K.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR SAME AS OGI.
       WORKING-STORAGE SECTION.
       01 OG TYPEDEF STRONG.
          05 OG-K PIC X.
          05 OG-R USAGE OBJECT REFERENCE.
       01 OGI TYPE OG.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
