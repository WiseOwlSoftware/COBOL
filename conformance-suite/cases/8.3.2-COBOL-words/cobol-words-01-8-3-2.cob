      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1673-null-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1673 - at COBOL-85 NULL is not a reserved word (the
      *> predefined NULL of ISO §2023:8.4.3.10 and its §2023:8.9 reservation are
      *> COBOL-2002 additions; reserved-words.json r85 false), so it is
      *> a user-defined word there (the positive twin is
      *> pb655_post85_words_user_words, which DECLARES a data item NULL).
      *> This program declares none, so every NULL below - a VALUE
      *> operand, a condition-name's VALUE operand, a DISPLAY operand and
      *> a relation operand - names nothing declared: the §2023:8.4.2.1
      *> undefined reference ("a statement shall contain a reference that
      *> uniquely identifies that resource"), COBOL1639, never the 2002
      *> §2023:8.4.3.10.3 SR1 context rule (COBOL2576) of a NULL the edition
      *> does not have. At 2002 and later the same source is the SR1
      *> refusal (_unassigned/w69y-pb939-value-null).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1673N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE NULL.
       01 C PIC X.
          88 C-NULL VALUE NULL.
       PROCEDURE DIVISION.
           DISPLAY "A=" NULL
           IF A = NULL DISPLAY "EQ" END-IF
           STOP RUN.
      *>--- test
      *> id: pb1673-set-null-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1673, the SET arm (review w20261769b R1-2). At
      *> COBOL-85 §2023:8.9 does not reserve NULL (reserved-words.json r85
      *> false), so it is a user-defined word, and this program
      *> declares none: the NULL sending operand of each SET below
      *> names nothing declared - the §2023:8.4.2.1 undefined reference
      *> ("a statement shall contain a reference that uniquely
      *> identifies that resource"), COBOL1639. It is never the 2002
      *> object-reference SET's §2023:14.9.39.3 SR8 receiving-item rule
      *> (COBOL0867) of a facility the edition does not have. The
      *> sibling positions (VALUE, DISPLAY, a relation) are
      *> pb1673-null-undeclared-at-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1673S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3 INDEXED BY IX.
       01 X PIC X.
       PROCEDURE DIVISION.
           SET IX TO NULL.
           SET X TO NULL.
           STOP RUN.
      *>--- test
      *> id: pb3794-message-reserved-85-2002
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3794 - the edition half of pb3794_message_data_item_continue_phrase. MESSAGE is a reserved
      *> word at COBOL-85 and COBOL-2002 (the communication facility's word; reserved-words.json r85/r2002 true)
      *> and is not on the 2023 8.9 list, so the same declaration that is legal at 2023 is refused there by
      *> 8.3.2.1 1): "Reserved words shall not be used as user-defined words or system-names." Expected:
      *> COBOL0901 naming MESSAGE. It fails if the gate admits the word as a name where 8.9 reserves it, which
      *> would also make the 2023 success of the twin a property of no edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3794MSGR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MESSAGE   PIC 9     VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY MESSAGE
           STOP RUN.
      *>--- test
      *> id: pb3794-multiple-reserved-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3794 - the edition half of pb3794_multiple_data_item_lock_on_multiple. 8.9 reserves MULTIPLE
      *> at COBOL-85 (the MULTIPLE FILE TAPE clause's word; reserved-words.json r85 true), so 8.3.2.1 1) -
      *> "Reserved words shall not be used as user-defined words or system-names" - refuses the declaration that
      *> 2002, 2014 and 2023 accept. Expected: COBOL0901 naming MULTIPLE. It fails if the gate admits the word as
      *> a name where 8.9 reserves it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3794MULTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MULTIPLE PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY MULTIPLE.
           STOP RUN.
      *>--- test
      *> id: pb4153-invoke-argument-self-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4153, the SELF arm of PB655 / PB1673. At
      *> COBOL-85 §2023:8.9 does not reserve SELF (reserved-words.json
      *> r85 false), so it is a user-defined word, and this program
      *> declares none: the SELF written as an argument of an INVOKE statement (§2023:14.9.23.2)
      *> names nothing declared - the §2023:8.4.2.1 undefined reference
      *> ("a statement shall contain a reference that uniquely
      *> identifies that resource"), COBOL1639. It is never a rule
      *> of the 2002 predefined object references (§2023:14.9.39.3 SR8 /
      *> SR9, §2023:8.4.3.8.3 SR1 / SR3), which describe a facility the
      *> edition does not have. The 2002 half is pb496_active_class_positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4153F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           INVOKE NULL "M" USING SELF.
           STOP RUN.
      *>--- test
      *> id: pb4153-invoke-receiver-super-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4153, the SUPER arm of PB655 / PB1673. At
      *> COBOL-85 §2023:8.9 does not reserve SUPER (reserved-words.json
      *> r85 false), so it is a user-defined word, and this program
      *> declares none: the SUPER written as the receiver of an INVOKE statement (§2023:14.9.23.2)
      *> names nothing declared - the §2023:8.4.2.1 undefined reference
      *> ("a statement shall contain a reference that uniquely
      *> identifies that resource"), COBOL1639. It is never a rule
      *> of the 2002 predefined object references (§2023:14.9.39.3 SR8 /
      *> SR9, §2023:8.4.3.8.3 SR1 / SR3), which describe a facility the
      *> edition does not have. The 2002 half is pb496_active_class_positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4153E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           INVOKE SUPER "M".
           STOP RUN.
      *>--- test
      *> id: pb4153-property-of-self-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4153, the SELF arm of PB655 / PB1673. At
      *> COBOL-85 §2023:8.9 does not reserve SELF (reserved-words.json
      *> r85 false), so it is a user-defined word, and this program
      *> declares none: the SELF written as the object of an object-property identifier (§2023:8.4.3.9)
      *> names nothing declared - the §2023:8.4.2.1 undefined reference
      *> ("a statement shall contain a reference that uniquely
      *> identifies that resource"), COBOL1639. It is never a rule
      *> of the 2002 predefined object references (§2023:14.9.39.3 SR8 /
      *> SR9, §2023:8.4.3.8.3 SR1 / SR3), which describe a facility the
      *> edition does not have. The 2002 half is pb496_active_class_positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4153H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           MOVE P OF SELF TO X.
           STOP RUN.
      *>--- test
      *> id: pb4153-raise-self-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4153, the SELF arm of PB655 / PB1673. At
      *> COBOL-85 §2023:8.9 does not reserve SELF (reserved-words.json
      *> r85 false), so it is a user-defined word, and this program
      *> declares none: the SELF written as the object of a RAISE statement (§2023:14.9.29.2)
      *> names nothing declared - the §2023:8.4.2.1 undefined reference
      *> ("a statement shall contain a reference that uniquely
      *> identifies that resource"), COBOL1639. It is never a rule
      *> of the 2002 predefined object references (§2023:14.9.39.3 SR8 /
      *> SR9, §2023:8.4.3.8.3 SR1 / SR3), which describe a facility the
      *> edition does not have. The 2002 half is pb815_raising_factory_interface.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4153G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           RAISE SELF.
           STOP RUN.
      *>--- test
      *> id: pb4153-relation-self-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4153, the SELF arm of PB655 / PB1673. At
      *> COBOL-85 §2023:8.9 does not reserve SELF (reserved-words.json
      *> r85 false), so it is a user-defined word, and this program
      *> declares none: the SELF written as an operand of a relation condition (§2023:8.8.4.2.2)
      *> names nothing declared - the §2023:8.4.2.1 undefined reference
      *> ("a statement shall contain a reference that uniquely
      *> identifies that resource"), COBOL1639. It is never a rule
      *> of the 2002 predefined object references (§2023:14.9.39.3 SR8 /
      *> SR9, §2023:8.4.3.8.3 SR1 / SR3), which describe a facility the
      *> edition does not have. The 2002 half is pb496_active_class_positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4153C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           IF X = SELF DISPLAY "Y".
           STOP RUN.
      *>--- test
      *> id: pb4153-relation-super-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4153, the SUPER arm of PB655 / PB1673. At
      *> COBOL-85 §2023:8.9 does not reserve SUPER (reserved-words.json
      *> r85 false), so it is a user-defined word, and this program
      *> declares none: the SUPER written as an operand of a relation condition (§2023:8.8.4.2.2)
      *> names nothing declared - the §2023:8.4.2.1 undefined reference
      *> ("a statement shall contain a reference that uniquely
      *> identifies that resource"), COBOL1639. It is never a rule
      *> of the 2002 predefined object references (§2023:14.9.39.3 SR8 /
      *> SR9, §2023:8.4.3.8.3 SR1 / SR3), which describe a facility the
      *> edition does not have. The 2002 half is pb496_active_class_positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4153D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           IF X = SUPER DISPLAY "Y".
           STOP RUN.
      *>--- test
      *> id: pb4153-set-self-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4153, the SELF arm of PB655 / PB1673. At
      *> COBOL-85 §2023:8.9 does not reserve SELF (reserved-words.json
      *> r85 false), so it is a user-defined word, and this program
      *> declares none: the SELF written as the sending operand of SET Format 5 (§2023:14.9.39.2)
      *> names nothing declared - the §2023:8.4.2.1 undefined reference
      *> ("a statement shall contain a reference that uniquely
      *> identifies that resource"), COBOL1639. It is never a rule
      *> of the 2002 predefined object references (§2023:14.9.39.3 SR8 /
      *> SR9, §2023:8.4.3.8.3 SR1 / SR3), which describe a facility the
      *> edition does not have. The 2002 half is pb451_set_format5_self_sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4153A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           SET X TO SELF.
           STOP RUN.
      *>--- test
      *> id: pb4153-set-super-undeclared-at-85
      *> rules: [SR-8.3.2.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4153, the SUPER arm of PB655 / PB1673. At
      *> COBOL-85 §2023:8.9 does not reserve SUPER (reserved-words.json
      *> r85 false), so it is a user-defined word, and this program
      *> declares none: the SUPER written as the sending operand of SET Format 5 (§2023:14.9.39.2)
      *> names nothing declared - the §2023:8.4.2.1 undefined reference
      *> ("a statement shall contain a reference that uniquely
      *> identifies that resource"), COBOL1639. It is never a rule
      *> of the 2002 predefined object references (§2023:14.9.39.3 SR8 /
      *> SR9, §2023:8.4.3.8.3 SR1 / SR3), which describe a facility the
      *> edition does not have. The 2002 half is pb451_set_format5_self_sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4153B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
           SET X TO SUPER.
           STOP RUN.
