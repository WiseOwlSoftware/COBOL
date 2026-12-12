*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb916-message-tag-introduction
*> rules: [GR-13.18.60.4-9]
*> portable: unverified
*>---
      *> kb/Work PB916 - BELOW COBOL-2023 the entry draws the ORDINARY INTRODUCTION GATE, and only that.
      *> ISO 13.18.60.4 GR9: "The MESSAGE-TAG clause specifies that a data item is a message-tag data item"
      *> (cite.py --check 13.18.60.4 "The MESSAGE-TAG clause specifies" OK, General rules 9).  The word is reserved
      *> from COBOL-2023 only (8.9; Annex E.2 item 25), so at 85, 2002 and 2014 this entry names a facility the
      *> edition does not have: COBOL0900 "USAGE MESSAGE-TAG requires COBOL-2023".
      *> At 2023 the usage exists and binds the message-tag category (message-tag-usage).  COBOL1943, the decline
      *> since retired by kb/Work PB4740, used to fire at 85, 2002 and 2014 too, byte for byte the 2023
      *> message, although its own text says that below 2023 "the word is a user-defined word and the entry draws
      *> the ordinary introduction gate" - the Annex A.3 decline pre-empted the gate it described.  The harness
      *> checks that the named code is REPORTED; that the decline is no longer reported below 2023 is held by
      *> MessageTagIntroductionGateTests.  Refused at 85, 2002 and 2014; the 2023 cell is pb487.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB916MTI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
*>--- test
*> id: a42-screen-usage
*> rules: [SR-13.18.60.3-17]
*> portable: unverified
*>---
      *> ISO 13.18.60 - the USAGE clause of a screen description entry
      *> Annex A.4.2 (ACCEPT and DISPLAY screen handling) is Not claimed - docs/CONFORMANCE.md
      *> section 5; A.4.1 admits an optional element's syntax only when support is claimed.
      *> Witness for kb/Work PB260.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42USG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 USAGE IS DISPLAY.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb544-message-tag-usage-exclusive
*> rules: [SR-13.18.60.3-21]
*> portable: unverified
*>---
      *> kb/Work PB544 — §2023:13.18.60.3 syntax rule 21: "If MESSAGE-TAG is specified, no other usage clauses
      *> shall be specified in the data description entry."
      *> ⛔ THE RULE HAD NO SUBJECT. USAGE MESSAGE-TAG is an Annex A.3 item-4 processor-dependent element this
      *> compiler once declined BY NAME (COBOL1943, retired by kb/Work PB4740) — but a usage still has syntax rules, and
      *> this entry used to compile with NO DIAGNOSTIC AT ALL, not even the decline: the binder kept a single
      *> `usageText` that each successive USAGE clause overwrote, so the entry bound as a plain DISPLAY item
      *> and SR21's subject — the SET of usage clauses in the entry — did not exist. COBOL2158 is raised
      *> from the clause LIST, BEFORE and independently of the decline, so the rule is enforced whichever
      *> order the two clauses are written in.
      *> All four editions refuse it (kb/Work PB916 took the sweep PB544 had to hold back). MESSAGE-TAG is an
      *> Annex E.2 item-25 COBOL-2023 addition, so below 2023 the entry ALSO draws the COBOL0900 introduction gate
      *> (usage-message-tag-2023); SR21 is a rule
      *> of the usage clause and is reported beside the gate, as COBOL1958 is beside FUNCTION-POINTER's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB544EX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M USAGE MESSAGE-TAG USAGE DISPLAY PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
