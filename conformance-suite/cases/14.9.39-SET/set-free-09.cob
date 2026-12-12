*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb212-set-numeric-from-literal
*> rules: [SR-14.9.39.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR4: "If identifier-1 references a numeric data item,
      *> index-name-2 shall be specified." A literal is arithmetic-
      *> expression-1, not index-name-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET N TO 3.
           DISPLAY N.
           STOP RUN.
*>--- test
*> id: pb4209-set-to-zero-numeric-receiver
*> rules: [SR-14.9.39.3-4]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR4: "If identifier-1 references a numeric data item,
      *> index-name-2 shall be specified." (cite.py: OK  §2023:14.9.39.3 SR4). The
      *> bare ZERO is arithmetic-expression-1, not index-name-2, so the
      *> statement is refused. kb/Work PB4209: the refusal quotes the sender AS
      *> THE PROGRAMMER WROTE IT. The token rewriter gives a bare ZERO in an
      *> arithmetic slot the text "0", and the message used to print TO '0'.
      *> Fails if the message spells the rewritten token instead of the source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4209A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET WS-N TO ZERO + 1
           DISPLAY WS-N
           STOP RUN.
*>--- test
*> id: pb5978-set-integer-item-cites-sr4-2014
*> rules: [SR-14.9.39.3-4]
*> portable: unverified
*>---
      *> kb/Work PB5978. A refusal at 2014. §2014:14.9.35.2 SR4: "If identifier-1 references a numeric data
      *> item, index-name-2 shall be specified" (§2023:14.9.39.3 SR4 the same words). K is a numeric data
      *> item and SET K TO 3 sends an integer, so the program is refused (COBOL2326), and at 2014 the message
      *> cites the 2014 rule, not the 2023 one it cited before the fix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978S4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
           SET K TO 3
           DISPLAY "NOT REFUSED"
           STOP RUN.
*>--- test
*> id: pb454-set-option2-switch-name
*> rules: [SR-14.9.39.3-5]
*> portable: unverified
*>---
      *> kb/Work PB454 - an Option-2 switch clause (status condition-names, NO mnemonic-name) declares
      *> nothing SET Format 3 can name. ISO 14.9.39.3 SR5: "Mnemonic-name-1 shall be associated with an
      *> external switch, the status of which may be altered." (python scripts/spec/cite.py --check
      *> 14.9.39.3 "Mnemonic-name-1 shall be associated with an external switch, the status of which may be
      *> altered" -> OK 14.9.39.3 5)). SWITCH-1 is a switch-name - "A switch-name identifies an
      *> implementor-defined external switch" (cite.py --check 8.3.2.3.11 -> OK) - not a mnemonic-name, so
      *> `SET SWITCH-1 TO ON` is refused at every edition. The binder used to enter the switch-NAME itself
      *> into its switch-mnemonic map when the entry had no mnemonic, so this statement bound and ran,
      *> printing ON; SET now reads the ONE mnemonic registry, whose rows come only from written mnemonics,
      *> and the diagnostic says SWITCH-1 is itself a switch-name.
      *> The conforming Option-1 spelling is 85/nested_special_names_inheritance (SWITCH-1 IS SW1 ... SET SW1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB454NEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SWITCH-1 TO ON.
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF" END-IF.
           STOP RUN.
*>--- test
*> id: pb1314-set-false-operand-not-condition-name
*> rules: [SR-14.9.39.3-6]
*> portable: unverified
*>---
*> kb/Work PB1314 - ISO 14.9.39.3 SR6: "Condition-name-1 shall be associated with a conditional variable."
*> U is a plain numeric item, so the operand of the SECOND group is refused. The refusal has always been
*> right; what this case pins is that the message quotes the phrase THAT GROUP WROTE. ISO 14.9.39.2 Format 4
*> prints `{ condition-name-1 } ... TO { TRUE | FALSE }` as one repeatable unit, so a statement may write TRUE in
*> one group and FALSE in the next (GR8 reads it as a separate SET per condition-name). The diagnostic used to
*> hard-code `TO TRUE`, so `U TO FALSE` was reported as "SET 'U' TO TRUE", a statement nobody wrote.
*> The first group is a conforming TRUE group, so a message that took its phrase from the first group, or from
*> the statement, would still misquote U.
*> cite.py: OK  14.9.39.3 6)
*> Refused COBOL1757 at every edition (U is a data item, a resource of the wrong category, kb/Work PB6355); at 85 the FALSE phrase draws its introduction gate as well.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1314NF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V PIC 9.
   88 V-ON VALUE 1.
01 U PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    SET V-ON TO TRUE U TO FALSE.
    STOP RUN.
*>--- test
*> id: pb1314-set-false-switch-status-condition-name
*> rules: [SR-14.9.39.3-6]
*> portable: unverified
*>---
*> kb/Work PB1314 - the switch-status arm of the SR6 refusal, the sibling of
*> pb390-set-switch-status-condition-name (which writes TRUE). ISO 14.9.39.3 SR6: "Condition-name-1 shall be
*> associated with a conditional variable." SW-ON is a SPECIAL-NAMES condition-name (8.4.4.1's second kind),
*> associated with the status of an external switch and not with a conditional variable, so Format 4 refuses it
*> whichever of TRUE / FALSE is written. Both arms of RejectSetConditionName hard-coded `TO TRUE`; this one is
*> the arm that names the switch, and it must quote FALSE when FALSE is what the program wrote.
*> cite.py: OK  14.9.39.3 6)
*> Refused COBOL1757 at every edition; at 85 the FALSE phrase draws its introduction gate as well.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1314SW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SWITCH-1 IS SW-M ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
PROCEDURE DIVISION.
MAIN-P.
    SET SW-ON TO FALSE.
    STOP RUN.
*>--- test
*> id: pb390-set-switch-status-condition-name
*> rules: [SR-14.9.39.3-6]
*> portable: unverified
*>---
*> kb/Work PB390 - ISO 14.9.39.3 SR6: "Condition-name-1 shall be associated with a conditional variable."
*> 8.4.4.1 says there are TWO kinds of condition-name - the level-88 kind, associated with a conditional
*> variable, and the SPECIAL-NAMES kind, associated with the on/off status of an implementor-defined
*> switch - and SET Format 4 admits only the first. The switch is set through Format 3, whose general
*> format (rendered from the printed page, not the OCR) prints mnemonic-name-1 and no condition-name.
*> SW-ON is the DISCRIMINATING operand: the rule exists for exactly this case, and before PB390 the
*> compiler compiled the program and aborted the run unit under "SET 'SW-ON' TO TRUE (not a
*> condition-name)" - a message denying the very fact the rule turns on, since SW-ON IS a condition-name.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB390SETSR6.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SWITCH-1 IS SW-M ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
PROCEDURE DIVISION.
MAIN.
    SET SW-ON TO TRUE.
    STOP RUN.
*>--- test
*> id: pb6355-set-format4-operand-wrong-category
*> rules: [SR-14.9.39.3-6]
*> portable: unverified
*>---
*> kb/Work PB6355. SET Format 4's condition-name-1 "shall be associated with a conditional variable" (§2023:14.9.39.3 SR6;
*> §2014:14.9.35.2 SR6; §2002:14.8.35.2 SR6; §1985:VI.6.23.3 SR6 "must be", each checked with cite.py --check). W is a data item:
*> the name identifies a resource, so the refusal says what W IS and that the format wants a condition-name (COBOL1757, the
*> statement-operand-rule code SET's Format 3 and Format 4 switch arms raise), never COBOL1639's "identifies no resource". COBOL1639
*> stays for a name nothing declares.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6355WC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9.
PROCEDURE DIVISION.
MAIN-PARA.
    SET W TO TRUE.
    STOP RUN.
*>--- test
*> id: pb6488-s2-set-switch-2002
*> rules: [SR-14.9.39.3-6]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb390-set-switch-status-condition-name, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> kb/Work PB390 - ISO 14.9.39.3 SR6: "Condition-name-1 shall be associated with a conditional variable."
*> 8.4.4.1 says there are TWO kinds of condition-name - the level-88 kind, associated with a conditional
*> variable, and the SPECIAL-NAMES kind, associated with the on/off status of an implementor-defined
*> switch - and SET Format 4 admits only the first. The switch is set through Format 3, whose general
*> format (rendered from the printed page, not the OCR) prints mnemonic-name-1 and no condition-name.
*> SW-ON is the DISCRIMINATING operand: the rule exists for exactly this case, and before PB390 the
*> compiler compiled the program and aborted the run unit under "SET 'SW-ON' TO TRUE (not a
*> condition-name)" - a message denying the very fact the rule turns on, since SW-ON IS a condition-name.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S2SETSWITCH2002.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SWITCH-1 IS SW-M ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
PROCEDURE DIVISION.
MAIN.
    SET SW-ON TO TRUE.
    STOP RUN.
*>--- test
*> id: pb6356-set-condition-false-with-false-phrase
*> rules: [SR-14.9.39.3-7]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB6356. SET condition-name TO FALSE is a COBOL-2002 construct. §2002:14.8.35.2 SR7: "If the FALSE phrase is
*> specified, the FALSE phrase shall be specified in the VALUE clause of the data description entry for condition-name-1."
*> (the same rule is §2014:14.9.35.2 SR7 and §2023:14.9.39.3 SR7; each checked with cite.py --check.) W-ON writes the
*> phrase, so SR7 is met at every edition from 2002 on.
*> §2002:14.8.35.3 GR5: TRUE places "the literal in the VALUE clause associated with condition-name-1" in the conditional
*> variable; GR6: FALSE places "the literal in the FALSE phrase of the VALUE clause associated with condition-name-1".
*>   SET W-ON TO TRUE   -> W = 1
*>   SET W-ON TO FALSE  -> W = 0
*> Fails if the statement is refused despite the phrase, or if FALSE places anything but its own literal.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6356OK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9 VALUE 5.
   88 W-ON VALUE 1 WHEN SET TO FALSE 0.
PROCEDURE DIVISION.
MAIN-PARA.
    SET W-ON TO TRUE.
    DISPLAY "TRUE=" W.
    SET W-ON TO FALSE.
    DISPLAY "FALSE=" W.
    GOBACK.
END PROGRAM PB6356OK.
*>--- test
*> id: pb6356-set-condition-false-without-phrase-gate-only
*> rules: [SR-14.9.39.3-7]
*> portable: unverified
*>---
*> kb/Work PB6356. W-ON writes no WHEN SET TO FALSE phrase and the statement says TO FALSE. SET condition-name TO FALSE is a
*> COBOL-2002 construct (§2002:14.8.35.2 SR7), so at --std 85 the edition gate COBOL0900 is the one refusal: the SR7 screen
*> (COBOL2049) belongs to the editions that have the phrase and says nothing at 85. From 2002 on COBOL2049 is the refusal, citing
*> that edition's own SR7 (§2002:14.8.35.2, §2014:14.9.35.2, §2023:14.9.39.3; the per-edition text is pinned in
*> SetFormat4OperandRefusalTests, which also asserts the absence of COBOL2049 at 85).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6356NG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9.
   88 W-ON VALUE 1.
PROCEDURE DIVISION.
MAIN-PARA.
    SET W-ON TO FALSE.
    STOP RUN.
*>--- test
*> id: pb456-set-object-sender-numeric-receiver
*> rules: [SR-14.9.39.3-8]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR8 - "Identifier-3 shall be any item of class object that is permitted as a receiving
      *> item." SET N4 TO U writes an item of class object as the SENDER, and no other general format can hold
      *> that sender: Format 1's sending brace is { arithmetic-expression-1 | index-name-2 | identifier-2 },
      *> 8.8.1.1 admits only numeric operands in an arithmetic expression, and SR2 makes identifier-2 "a data
      *> item of class index". Format 5 is therefore the only format this statement can be, and its receiving
      *> operand rule refuses N4 - a PIC 9(4) item is not of class object.
      *> ⛔ It used to reach the ARITHMETIC screen instead (COBOL0844, "'U' ... is not a numeric operand"),
      *> because the format was selected from the receiving list alone and Format 1's identifier-1 brace admits
      *> any identifier. The diagnostic was true of 8.8.1.1 and silent about the rule the program broke. Two
      *> OoSpineTests cases measured it, and they are what dropped this cluster from train 40.
      *> Rejected from 2002: USAGE OBJECT REFERENCE and Format 5 are COBOL-2002 introductions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB456N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 N4 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET N4 TO U
           STOP RUN.
