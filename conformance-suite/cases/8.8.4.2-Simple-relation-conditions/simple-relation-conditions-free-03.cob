*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: message-tag-refused-strong-group-ordering
*> rules: [SR-8.8.4.2.3-4]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 8.8.4.2.3 SR4: "Strongly-typed group items that contain elementary items of class boolean, message-
      *> tag, object, or pointer, may be compared only for equality or inequality." (cite.py --check 8.8.4.2.3 OK,
      *> SR 4.)
      *> G1 > G2 over two strongly-typed groups of one type that contain a message tag is refused.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDSTRONGGROUPOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TGA PIC X(3).
          05 TGT USAGE MESSAGE-TAG.
       01 G1 TYPE TG.
       01 G2 TYPE TG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF G1 > G2 DISPLAY "X" END-IF
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDSTRONGGROUPOR.
*>--- test
*> id: pb1469-strong-program-pointer-ordering
*> rules: [SR-8.8.4.2.3-4]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.3 SR4 - "Strongly-typed group items that contain elementary items of class boolean,
      *> message-tag, object, or pointer, may be compared only for equality or inequality." Class POINTER is
      *> three categories (8.5.2.1 Table 2): data-pointer, program-pointer and function-pointer. The screen used
      *> to list CATEGORIES and missed program-pointer, so this ordering compiled clean and aborted the run unit
      *> (kb/Work PB1469). The equality of the same groups is legal (strong_group_element_order, P1/P2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1469-PP-ORDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P-T TYPEDEF STRONG.
          05 PX USAGE PROGRAM-POINTER.
       01 T1 TYPE P-T.
       01 T2 TYPE P-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF T1 > T2 DISPLAY "GT" ELSE DISPLAY "LE" END-IF
           STOP RUN.
*>--- test
*> id: message-tag-refused-relation-figurative
*> rules: [SR-8.8.4.2.3-5]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-4 - a message tag compared with a figurative constant is refused.
      *> ISO 8.8.4.2.3 SR5: "Identifier-3 and identifier-4 shall reference data items of class message-tag,
      *> object, or pointer, and shall be of the same category." (cite.py --check 8.8.4.2.3 OK, SR 5.) A figurative
      *> constant is no data item of those classes, and 8.4.3.10.3 SR1 admits NULL alone as the predefined operand
      *> (cite.py --check 8.4.3.10.3 OK, SR 1). The relation was accepted and the SPACE rendered as the NULL tag, so
      *> the program printed A.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTRELFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF T = SPACE DISPLAY "A" END-IF
           STOP RUN.
       END PROGRAM MTRELFIG.
*>--- test
*> id: message-tag-refused-relation-with-pointer
*> rules: [SR-8.8.4.2.3-5]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 8.8.4.2.3 SR5: "Identifier-3 and identifier-4 shall reference data items of class message-tag,
      *> object, or pointer, and shall be of the same category." (cite.py --check 8.8.4.2.3 OK, SR 5.)
      *> A message tag is compared with a data pointer: both are of the three classes but they are of different
      *> categories.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDRELATIONWITHP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF T = P DISPLAY "X" END-IF
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDRELATIONWITHP.
*>--- test
*> id: pb399-pointer-relation-category-mix
*> rules: [SR-8.8.4.2.3-5]
*> portable: unverified
*>---
      *> ISO §2023:8.8.4.2.3 SR5 (FORMAT 3): "Identifier-3 and identifier-4 shall reference data items of class
      *> message-tag, object, or pointer, and shall be of the same category."  §2023:8.8.4.2.1 GR11 states the
      *> same restriction from the other side — a comparison is defined for "Two operands of class pointer
      *> where each operand is of the same category."  A data-pointer and a program-pointer are ONE class
      *> (§2023:8.5.2.1 Table 2 gathers data-pointer, function-pointer and program-pointer into class pointer)
      *> and TWO categories.
      *>
      *> ⛔ NEITHER HALF OF THE OLD BAND ASKED SR5'S CATEGORY QUESTION, and both asked class membership as
      *> `Pic?.Category == PicCategory.Pointer` — one of the three categories Table 2 folds — so a
      *> program-pointer operand answered "not a pointer" and the whole band stayed silent on it, ordering
      *> relations included (kb/Work PB399).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399PCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P  USAGE POINTER.
       01 WS-PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           IF WS-P = WS-PP
               DISPLAY "CAT-EQ"
           END-IF.
           STOP RUN.
*>--- test
*> id: pointer-refused-relation-figurative
*> rules: [SR-8.8.4.2.3-5]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-4 (the pointer sibling of message-tag-refused-relation-figurative) - a data pointer
      *> compared with a figurative constant is refused.
      *> ISO 8.8.4.2.3 SR5: "Identifier-3 and identifier-4 shall reference data items of class message-tag,
      *> object, or pointer, and shall be of the same category." (cite.py --check 8.8.4.2.3 OK, SR 5.) A figurative
      *> constant is no data item of those classes, and 8.4.3.10.3 SR1 admits NULL alone as the predefined operand
      *> (cite.py --check 8.4.3.10.3 OK, SR 1). The relation was accepted and the SPACE rendered as the NULL address.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRRELFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF P = SPACE DISPLAY "A" END-IF
           STOP RUN.
       END PROGRAM PTRRELFIG.
*>--- test
*> id: w59-relation-object-vs-pointer
*> rules: [SR-8.8.4.2.3-5]
*> portable: unverified
*>---
      *> ISO §2023:8.8.4.2.3 SR5 (kb/Work R43 / PB1198, the LIVE halves of SR-8.8.4.2.3-5): "Identifier-3 and
      *> identifier-4 shall reference data items of class message-tag, object, or pointer, and shall be of the
      *> same category." An object reference and a data-pointer are of different classes and so of different
      *> categories; the relation is refused. The message-tag third of the rule is message-tag-refused-relation-with-pointer.
      *> The pointer-vs-program-pointer half is
      *> negative/pb399-pointer-relation-category-mix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W59OBJPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-O USAGE OBJECT REFERENCE.
       01 WS-P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           IF WS-O = WS-P
               DISPLAY "EQ"
           END-IF.
           STOP RUN.
