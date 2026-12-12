*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb134_scope_terminators
*> rules: [FMT-14.9.1.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB134 - END-ACCEPT (ISO 14.9.1.2, 2002+): the terminator token existed in the lexer and
      *> NO parser rule - `ACCEPT X END-ACCEPT` was a syntax error at every edition while its edition gate
      *> sat registered and dead. It now parses and the 85 leg of the version matrix draws COBOL0816
      *> (END-DISPLAY's twin gate went live in the same change - it was accepted at 85 with no gate at all).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EA2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT W FROM TIME END-ACCEPT
           DISPLAY "OK"
           GOBACK.
END PROGRAM EA2.
*>--- test
*> id: pb2499-accept-mnemonic-qualified
*> rules: [FMT-14.9.1.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.1.2 Format 1: ACCEPT identifier-1 [ FROM mnemonic-name-1 ]. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYIN written with a qualifier is no ACCEPT statement at any edition. COBOL2269 (kb/Work PB2499).
      *> The grammar spelled the slot as a dataReference and the binder read only the word, so the
      *> suffix compiled clean and vanished; the slot is now a word and the suffix a named syntax error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499AQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSIN IS MYIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           ACCEPT WS-X FROM MYIN OF WS-G.
           STOP RUN.
*>--- test
*> id: pb2499-accept-mnemonic-refmod
*> rules: [FMT-14.9.1.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.1.2 Format 1: ACCEPT identifier-1 [ FROM mnemonic-name-1 ]. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYIN written with a reference modification is no ACCEPT statement at any edition. COBOL2269 (kb/Work PB2499).
      *> The grammar spelled the slot as a dataReference and the binder read only the word, so the
      *> suffix compiled clean and vanished; the slot is now a word and the suffix a named syntax error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499AR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSIN IS MYIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           ACCEPT WS-X FROM MYIN (1:1).
           STOP RUN.
*>--- test
*> id: pb2499-accept-mnemonic-subscript
*> rules: [FMT-14.9.1.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.1.2 Format 1: ACCEPT identifier-1 [ FROM mnemonic-name-1 ]. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYIN written with a subscript is no ACCEPT statement at any edition. COBOL2269 (kb/Work PB2499).
      *> The grammar spelled the slot as a dataReference and the binder read only the word, so the
      *> suffix compiled clean and vanished; the slot is now a word and the suffix a named syntax error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499AS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSIN IS MYIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           ACCEPT WS-X FROM MYIN (1).
           STOP RUN.
*>--- test
*> id: pb6119-accept-bare-verb
*> rules: [FMT-14.9.1.2, 1985-FMT-VI.6.5.2]
*> portable: unverified
*>---
*> kb/Work PB6119. §2023:14.9.1.2 Format 1 prints 'ACCEPT identifier-1 [ FROM mnemonic-name-1 ] ...' (§1985:VI.6.5.2 the same), identifier-1 required. ACCEPT is a
*> reserved word at every edition (§2023:8.9), so the sentence 'ACCEPT.' cannot be a paragraph header and is the ACCEPT statement without
*> its operand. The parser's choice among the statements that begin with ACCEPT failed before any statement was entered, and the report
*> named no statement. WHAT THIS PINS: the refusal names the ACCEPT statement and the operand it still needs (COBOL5506, 'ends the ACCEPT
*> statement where an operand is still due'), not the bare COBOL0001 "cannot parse construct near '.'". The case fails if the bare error returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6119A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT.
           STOP RUN.
*>--- test
*> id: pb5856-accept-binary-packed-window
*> rules: [GR-14.9.1.4-4]
*> accept: [2023]
*> portable: unverified
*> stdin: pb5856-accept-binary-packed-window.in
*>---
      *> §2023:14.9.1.4 GR4b: when the device transfers more than the receiving item holds, "only the leftmost
      *> characters of the transferred data are stored"; the rest are ignored. The size compared is the item's size
      *> (PIC 9(4) is four characters as DISPLAY, COMP or COMP-3); the conversion of the stored characters
      *> is the implementor's (GR1, docs/conformance/7/DOC-A.1-1.md), but ignored characters cannot decide the value.
      *> From the record 12345678, D4, C4 and K4 each hold 1234; S4 (PIC S9(4) SIGN LEADING SEPARATE, five
      *> characters) reads 12345 and keeps its four low-order digits, 2345; SP (PIC S9(4) COMP-3) reads -123 from
      *> -123456 and holds -123; CV (PIC 9(3)V99 COMP, five characters) reads 12.50 from 12.50CR, as DV (DISPLAY) does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5856W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  D4  PIC 9(4).
       77  C4  PIC 9(4) COMP.
       77  K4  PIC 9(4) COMP-3.
       77  S4  PIC S9(4) SIGN LEADING SEPARATE.
       77  SP  PIC S9(4) COMP-3.
       77  CV  PIC 9(3)V99 COMP.
       77  DV  PIC 9(3)V99.
       PROCEDURE DIVISION.
       P1.
           ACCEPT D4.
           DISPLAY "D4[" D4 "]".
           ACCEPT C4.
           DISPLAY "C4[" C4 "]".
           ACCEPT K4.
           DISPLAY "K4[" K4 "]".
           ACCEPT S4.
           DISPLAY "S4[" S4 "]".
           ACCEPT SP.
           DISPLAY "SP[" SP "]".
           ACCEPT CV.
           DISPLAY "CV[" CV "]".
           ACCEPT DV.
           DISPLAY "DV[" DV "]".
           GOBACK.
END PROGRAM PB5856W.
*>--- test
*> id: message-tag-refused-accept
*> rules: [SR-14.9.1.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 14.9.1.3 SR1: "Identifier-1 shall reference neither a strongly-typed group item nor a data item of
      *> class index, message-tag, object, or pointer." (cite.py --check 14.9.1.3 OK, SR 1.)
      *> ACCEPT into a message tag is refused. Before PB4740 it reached the generated C# as a string store into
      *> the MessageTag struct.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDACCEPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT T
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDACCEPT.
*>--- test
*> id: pb139-accept-index-name
*> rules: [SR-14.9.1.3-1]
*> portable: unverified
*>---
      *> ISO 8.4.3.1.2: an index-name is not an identifier; 13.18.38.3 r7 closes the contexts that may
      *> reference one and ACCEPT is not among them. The context diagnostic, not UNDEFINED (kb/Work PB139).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB139N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          02 E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT IX
           STOP RUN.
*>--- test
*> id: pb139-accept-object-receiver
*> rules: [SR-14.9.1.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.1.3 SR1: identifier-1 shall not reference a data item of class object (kb/Work PB139).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB139N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE CBASE.
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT OREF
           STOP RUN.
*>--- test
*> id: pb139-accept-pointer-receiver
*> rules: [SR-14.9.1.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.1.3 SR1: identifier-1 shall not reference a data item of class pointer (kb/Work PB139).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB139N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT P
           STOP RUN.
*>--- test
*> id: pb139-accept-strong-group
*> rules: [SR-14.9.1.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.1.3 SR1: identifier-1 shall not reference a strongly-typed group item (kb/Work PB139).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB139N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TPT TYPEDEF STRONG.
          02 F1 PIC 9(4).
       01 V TYPE TPT.
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT V
           STOP RUN.
*>--- test
*> id: message-tag-refused-accept-temporal
*> rules: [SR-14.9.1.3-3]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - 14.9.1.3 SR3: "Identifier-2 shall not reference a data item of class alphabetic, boolean,
      *> index, message-tag, object, or pointer." (cite.py --check 14.9.1.3 OK, SR 3.) Identifier-2 is the receiver of the
      *> temporal format, here ACCEPT T FROM TIME. The twin of pb139-accept-boolean-temporal for the message-tag class.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTACCTIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           ACCEPT T FROM TIME
           STOP RUN.
       END PROGRAM MTACCTIME.
