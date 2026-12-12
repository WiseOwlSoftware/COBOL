*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2040-open-qualified-file-name
*> rules: [FMT-8.4.2.2.2]
*> portable: unverified
*>---
      *> kb/Work PB2040 - a file-name has no qualified format: ISO 8.4.2.2.2 prints qualified formats for
      *> data-names, condition-names, index-names and the other qualifiable names, and a file-name appears
      *> there only as the file-report-qualifier of another name. cite.py: OK 8.4.2.2.2.
      *> The operand used to reach the resolver as its glued text AOFB, so this program compiled clean,
      *> opened the unrelated file AOFB and printed DONE. Now the qualifier is refused by name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1031GPB2040OPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AOFB ASSIGN TO "w1031gpb2040.dat".
       DATA DIVISION.
       FILE SECTION.
       FD AOFB.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT A OF B.
           MOVE "WXYZ" TO R.
           WRITE R.
           CLOSE AOFB.
           DISPLAY "DONE".
           STOP RUN.
*>--- test
*> id: pb2040-sort-using-qualified-file-name
*> rules: [FMT-8.4.2.2.2]
*> portable: unverified
*>---
      *> kb/Work PB2040 - SORT ... USING file-name-2 is a file-name, written alone (ISO 8.4.2.2.2 gives a
      *> file-name no qualified format; cite.py: OK 8.4.2.2.2). The USING list resolved each operand by
      *> its base word, so the qualifier OF G was dropped in silence and the sort ran over IN1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1031GPB2040SORT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "w1031gpb2040a.dat".
           SELECT OUT1 ASSIGN TO "w1031gpb2040b.dat".
           SELECT S1 ASSIGN TO "w1031gpb2040s.dat".
       DATA DIVISION.
       FILE SECTION.
       FD IN1.
       01 R1 PIC X(4).
       FD OUT1.
       01 R2 PIC X(4).
       SD S1.
       01 SR PIC X(4).
       PROCEDURE DIVISION.
           SORT S1 ON ASCENDING KEY SR
               USING IN1 OF G GIVING OUT1.
           DISPLAY "DONE".
           STOP RUN.
*>--- test
*> id: pb6488-s2-filename-shape-2002
*> rules: [FMT-8.4.2.2.2]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb2040-open-qualified-file-name, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB2040 - a file-name has no qualified format: ISO 8.4.2.2.2 prints qualified formats for
      *> data-names, condition-names, index-names and the other qualifiable names, and a file-name appears
      *> there only as the file-report-qualifier of another name. cite.py: OK 8.4.2.2.2.
      *> The operand used to reach the resolver as its glued text AOFB, so this program compiled clean,
      *> opened the unrelated file AOFB and printed DONE. Now the qualifier is refused by name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2FILENAMESHAPE2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AOFB ASSIGN TO "w1031gpb2040.dat".
       DATA DIVISION.
       FILE SECTION.
       FD AOFB.
       01 R PIC X(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT A OF B.
           MOVE "WXYZ" TO R.
           WRITE R.
           CLOSE AOFB.
           DISPLAY "DONE".
           STOP RUN.
*>--- test
*> id: pb1280_redefines_entry_rules_legal
*> rules: [SR-8.4.2.2.1-2, SR-13.18.44.3-1, SR-13.18.44.3-2, SR-13.18.44.3-3, SR-13.18.44.3-8, SR-13.18.44.3-15]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1280 - THE LEGAL SPELLINGS NEXT TO THE REDEFINES ENTRY RULES (negatives pb1280-redefines-*).
      *>   13.18.44.3 SR7 + NOTE 1: `05 N / 05 N REDEFINES N / 05 M REDEFINES N` - M names the entry that ORIGINALLY defined
      *>     the area (the first N), so DISPLAY M shows the first character of "AB".
      *>   SR8: a level-1 data-name-2 WITHOUT the EXTERNAL clause may be redefined by a LARGER entry; a smaller or equal
      *>     redefiner is always legal, in bytes and in bits (F is 2 of D's 3 bits).
      *>   SR15 / 8.5.1.6.3: a character subject needs a byte boundary, and K redefines a bit item that BEGINS one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC X(2) VALUE "AB".
          05 N REDEFINES N PIC X(2).
          05 M REDEFINES N PIC X.
       01 X PIC X(4) VALUE "WXYZ".
       01 Y REDEFINES X PIC X(2).
       01 EX PIC X(4) EXTERNAL.
       01 EY REDEFINES EX PIC X(4).
       01 BIG PIC X(2) VALUE "PQ".
       01 BIG2 REDEFINES BIG PIC X(8).
       01 BITS.
          05 D PIC 1(8) USAGE BIT.
          05 K REDEFINES D PIC X.
          05 E PIC 1(3) USAGE BIT.
          05 F REDEFINES E PIC 1(2) USAGE BIT.
       PROCEDURE DIVISION.
           DISPLAY M " " Y " " BIG
           GOBACK.
END PROGRAM PB1280OK.
*>--- test
*> id: pb1292_source_operand_forms
*> rules: [SR-8.4.2.2.1-3, GR-13.18.53.4-1, GR-13.18.64.4-4, FMT-13.18.53.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1292 + PB1306 + PB1316 - the SOURCE clause's operand forms that need a 2002 construct (ISO
      *> 13.18.53), at their INTRODUCING edition: a VARYING counter as a SUBSCRIPT of a source item (the VARYING
      *> clause is 2002) and a numeric CONSTANT-NAME as an operand (the constant entry is 2002). The '85 forms - a
      *> subscripted or reference-modified identifier and a sum counter - are pb1292_source_forms_85.
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.18.53.2: the SOURCE operand is `{ identifier-1 | arithmetic-expression-1 }`.
      *> 13.18.64.4 GR4 NOTE: "this allows data-name-1 to be used as a source data item, as a subscript to a source
      *> data item or as part of the identifier in the DEFAULT clause."
      *> 13.18.64.3 SR2: the counter "may be referenced only within the current entry or a subordinate entry" - here
      *> the entry that holds the SOURCE clause is the entry that declares the counter.
      *> 13.18.64.4 GR3: occurrence 1 takes arithmetic-expression-1 (FROM), each later one adds arithmetic-expression-2.
      *> 13.10.3 SR2: "Except in a compiler directive, constant-name-1 may be used anywhere that a format specifies a
      *> literal of the class and category of constant-name-1." A numeric literal is an operand of
      *> arithmetic-expression-1 (8.8.1.1), so a numeric constant-name is a SOURCE operand.
      *> 13.18.53.3 SR3: an arithmetic-expression-1 operand needs a numeric entry (PIC 9 here).
      *>
      *> DERIVATION (WS-C = ABCDEFGHI, KC = 5):
      *>   LINE 1 - SOURCE KC places 5 at column 1 => `5`.
      *>   LINE 2 - K = 1, 3, 5 (FROM 1 BY 2) subscripts WS-CC: WS-CC(1) = A, WS-CC(3) = C, WS-CC(5) = E, at columns
      *>            1, 3, 5 (STEP 2) => `A C E`.
      *>   LINE 3 - the same with the subscript an expression of the counter: WS-CC(K + 1) = B, D, F => `B D F`.
      *> Fails (COBOL0899 'SOURCE KC does not resolve to a data item', 'a subscripted ... SOURCE operand ... is not
      *> yet implemented') on a binder whose identifier arm looks a NAME up in ordinary storage.
      *>
      *> THE READ-BACK IS BYTE-WISE ON PURPOSE (see pb565_report_repeating_entry).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1292SF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1292sf.txt".
           SELECT CHK ASSIGN TO "pb1292sf.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-SF.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-C   PIC X(9) VALUE "ABCDEFGHI".
       01  WS-C-TABLE REDEFINES WS-C.
           05  WS-CC PIC X OCCURS 9.
       01  KC CONSTANT AS 5.
       REPORT SECTION.
       RD  R-SF PAGE LIMIT 20 LINES.
       01  DET-A TYPE DETAIL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 SOURCE KC.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 3 TIMES STEP 2
                   VARYING K FROM 1 BY 2 SOURCE WS-CC(K).
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X OCCURS 3 TIMES STEP 2
                   VARYING J FROM 1 BY 2 SOURCE WS-CC(J + 1).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-SF.
           GENERATE DET-A.
           TERMINATE R-SF.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
END PROGRAM PB1292SF.
*>--- test
*> id: pb1306_varying_scope
*> rules: [SR-8.4.2.2.1-3, SR-13.18.64.3-2, SR-13.18.64.3-3, GR-13.18.64.4-1, GR-13.18.64.4-3, GR-13.18.64.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1306 - the VARYING clause's counter is a data item of its ENTRY, in scope for the entry and every
      *> subordinate entry (ISO 13.18.64), at the rule's INTRODUCING edition (the report writer VARYING clause, 2002).
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.18.64.4 GR1: "Each entry containing a VARYING clause establishes an independent temporary integer data
      *> item that shall be large enough to contain the maximum expected value." - the ENTRY, not only a printable
      *> leaf: a group entry's counter exists.
      *> 13.18.64.3 SR2: "This definition of data-name-1 may be referenced only within the current entry or a
      *> subordinate entry." and "Data-name-1 shall not be defined elsewhere in the source element, except as
      *> data-name-1 in another VARYING clause of an entry not subordinate to the subject of the current entry."
      *> NOTE "Such a reuse refers to a completely independent data item."
      *> 13.18.64.3 SR3: "...may be referenced in arithmetic-expression-2 of the same VARYING clause or in
      *> arithmetic-expression-1 or arithmetic-expression-2 of a VARYING clause in a subordinate entry."
      *> 13.18.64.4 GR3: "a) For the first occurrence, the value of arithmetic-expression-1 is moved to data-name-1.
      *> If the FROM phrase is absent, 1 is moved to data-name-1. b) For the second and subsequent occurrences, the
      *> value of arithmetic-expression-2 is added to data-name-1. If the BY phrase is absent, 1 is added."
      *> 13.18.64.4 GR4 NOTE: the counter may be used "as a source data item".
      *> 13.18.38.4 GR12: STEP is the horizontal interval between successive occurrences of the repeated item.
      *>
      *> DERIVATION (columns come from the STEP phrases, values from GR3):
      *>   LINE 1 - a GROUP entry's counter (03 OCCURS 3 TIMES STEP 5 VARYING K, 04 COLUMN 1 SOURCE K): K is 1, 2, 3
      *>            for the three occurrences of the 03 entry, printed at columns 1, 6, 11 => `1    2    3`.
      *>   LINE 2 - a SUBORDINATE entry names the counter in its FROM (SR3): J is 1, 2 (FROM 1, default BY 1); in
      *>            each occurrence of the 03 entry the 04 entry's own counter L starts again at FROM J * 10 + 1
      *>            (GR3 a: its first occurrence), so 11, 12 then 21, 22. The 03 entries are 10 columns apart and
      *>            the 04 occurrences 3 apart => 11 at column 1, 12 at 4, 21 at 11, 22 at 14.
      *>   LINE 3 - BY names its own counter (SR3): M = 1; then 1 + 1 = 2; then 2 + 2 = 4 => `1  2  4`.
      *>   LINES 4, 5 - the name N reused by two entries that are not subordinate to one another is two independent
      *>            counters (SR2 NOTE): FROM 1 gives 1, 2, 3 and FROM 5 BY 2 gives 5, 7, 9.
      *> Fails on a binder that keeps the counter only on the printable leaf (LINE 1 is COBOL0899 K does not
      *> resolve'), that cannot see an ancestor's counter (LINE 2, COBOL1639), that stages BY-names-K loud
      *> (LINE 3), or that counts L across the enclosing occurrences instead of restarting it (LINE 2).
      *>
      *> THE READ-BACK IS BYTE-WISE ON PURPOSE (see pb565_report_repeating_entry): LINE SEQUENTIAL is a COBOL-2023
      *> introduction, so a one-character record on a second SELECT over the same file reassembles each line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1306VS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1306vs.txt".
           SELECT CHK ASSIGN TO "pb1306vs.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-VS.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-VS PAGE LIMIT 20 LINES.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  OCCURS 3 TIMES STEP 5 VARYING K FROM 1 BY 1.
                   04  COLUMN 1 PIC 9 SOURCE K.
           02  LINE PLUS 1.
               03  OCCURS 2 TIMES STEP 10 VARYING J FROM 1.
                   04  COLUMN 1 PIC 99 OCCURS 2 TIMES STEP 3
                       VARYING L FROM J * 10 + 1 SOURCE L.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING M FROM 1 BY M SOURCE M.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING N FROM 1 SOURCE N.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3
                   VARYING N FROM 5 BY 2 SOURCE N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-VS.
           GENERATE DET-A.
           TERMINATE R-VS.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
END PROGRAM PB1306VS.
*>--- test
*> id: pb1476-type-condition-and-index-lapse
*> rules: [SR-8.4.2.2.1-4]
*> portable: unverified
*>---
      *> ISO 8.4.2.2.1 rule 4 is about 'the name' - a condition-name and an
      *>   index-name of a type declaration's member are definitions too
      *>   (13.18.58.4 GR1: subordinate entries and condition-name entries
      *>   'are part of the type declaration'). T1 is referenced by R in T2,
      *>   so CA and IX in T1 lapse the exemption and the unqualified
      *>   references below are ambiguous (kb/Work PB1476).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1476NCI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 X PIC X OCCURS 2 INDEXED BY IX.
          05 C PIC X.
             88 CA VALUE "A".
       01 T2 TYPEDEF.
          05 R TYPE T1.
       01 G.
          05 Y PIC X OCCURS 2 INDEXED BY IX.
          05 D PIC X VALUE "A".
             88 CA VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF CA DISPLAY "UNREACHABLE" END-IF
           SET IX TO 1
           STOP RUN.
*>--- test
*> id: pb1476-type-member-lapse
*> rules: [SR-8.4.2.2.1-4]
*> portable: unverified
*>---
      *> ISO 8.4.2.2.1: qualification is required unless '4) Any other
      *>   definition of the name is subordinate to a type declaration entry
      *>   for which the type-name is not referenced in any TYPE clause in the
      *>   source unit'. T1 is referenced by the TYPE clause of R inside T2 -
      *>   a TYPE clause in the source unit although T2 itself is unreferenced
      *>   - so X in T1 lapses the exemption and unqualified X is ambiguous
      *>   (kb/Work PB1476).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1476NLP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 X PIC X.
       01 T2 TYPEDEF.
          05 R TYPE T1.
       01 G.
          05 X PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1476_type_member_qualification
*> rules: [SR-8.4.2.2.1-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1476 - ISO 8.4.2.2.1 rule 4: qualification is not required
      *>   when 'Any other definition of the name is subordinate to a type
      *>   declaration entry for which the type-name is not referenced in any
      *>   TYPE clause in the source unit'. T1 IS referenced (by R inside T2),
      *>   so X needs qualification - X OF G is unique. U1's member M has ONE
      *>   copy (Z), so 13.18.58.4 GR1 needs no qualification for it ('If there
      *>   is more than one such group, qualification ... is necessary').
      *> Expected: GQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1476QUA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 X PIC X.
       01 T2 TYPEDEF.
          05 R TYPE T1.
       01 G.
          05 X PIC X VALUE "G".
       01 U1 TYPEDEF.
          05 M PIC X.
       01 Z TYPE U1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Q" TO M
           DISPLAY X OF G M
           GOBACK.
END PROGRAM PB1476QUA.
*>--- test
*> id: pb466-ambiguous-procedure-name
*> rules: [SR-8.4.2.2.1-6]
*> portable: unverified
*>---
*> kb/Work PB466 - an unqualified paragraph-name that more than one section declares. ISO 8.4.2.2.1:
*> "Identical user-defined names may be specified in a source unit; however, uniqueness shall be established
*> through qualification for each user-defined name explicitly referenced, except as specified in rules 2
*> through 6." Rule 1 ("No other name has the identical spelling") is false for DUP-A and DUP-B, and rule 6
*> ("The name is a paragraph-name and the section containing the reference also contains the named paragraph")
*> does not reach S-REF, which declares neither. 8.4.2.2.3 SR1 then requires "a sequence of qualifiers that
*> precludes any ambiguity of reference", and none is written - so every reference below is non-conforming and
*> owes a compile-time diagnostic (4.2.2). Rules 2 through 5 concern REDEFINES, VARYING, type declarations and
*> data-names subordinate to a common group; none reaches a paragraph-name.
*> The three statements are three distinct operand positions of the one resolution step: PERFORM
*> procedure-name-1, PERFORM ... THRU procedure-name-2 (written with an UNAMBIGUOUS first operand so the THRU
*> END is what is measured - an ambiguous range end would otherwise let an arbitrary SPAN of the program run),
*> and GO TO format 1. Rejected at all four editions: 8.4.2.2.1 is unchanged across them.
*> The legal counterparts - rule 6 resolution and an explicit IN qualifier - are the positive witness
*> conformance-suite/cases/8.4.2.2-Qualification/pb466_procedure_name_uniqueness.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB466AMBG.
       PROCEDURE DIVISION.
       S-REF SECTION.
       P-REF.
           DISPLAY "START".
           PERFORM DUP-A.
           PERFORM UNIQ-A THRU DUP-B.
           GO TO DUP-B.
       S-ONE SECTION.
       DUP-A.
           DISPLAY "ONE-A".
       UNIQ-A.
           DISPLAY "ONE-UNIQ".
       DUP-B.
           DISPLAY "ONE-B".
           STOP RUN.
       S-TWO SECTION.
       DUP-A.
           DISPLAY "TWO-A".
       DUP-B.
           DISPLAY "TWO-B".
           STOP RUN.
*>--- test
*> id: pb6488-s2-proc-ambiguous-2002
*> rules: [SR-8.4.2.2.1-6]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb466-ambiguous-procedure-name, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> kb/Work PB466 - an unqualified paragraph-name that more than one section declares. ISO 8.4.2.2.1:
*> "Identical user-defined names may be specified in a source unit; however, uniqueness shall be established
*> through qualification for each user-defined name explicitly referenced, except as specified in rules 2
*> through 6." Rule 1 ("No other name has the identical spelling") is false for DUP-A and DUP-B, and rule 6
*> ("The name is a paragraph-name and the section containing the reference also contains the named paragraph")
*> does not reach S-REF, which declares neither. 8.4.2.2.3 SR1 then requires "a sequence of qualifiers that
*> precludes any ambiguity of reference", and none is written - so every reference below is non-conforming and
*> owes a compile-time diagnostic (4.2.2). Rules 2 through 5 concern REDEFINES, VARYING, type declarations and
*> data-names subordinate to a common group; none reaches a paragraph-name.
*> The three statements are three distinct operand positions of the one resolution step: PERFORM
*> procedure-name-1, PERFORM ... THRU procedure-name-2 (written with an UNAMBIGUOUS first operand so the THRU
*> END is what is measured - an ambiguous range end would otherwise let an arbitrary SPAN of the program run),
*> and GO TO format 1. Rejected at all four editions: 8.4.2.2.1 is unchanged across them.
*> The legal counterparts - rule 6 resolution and an explicit IN qualifier - are the positive witness
*> conformance-suite/cases/8.4.2.2-Qualification/pb466_procedure_name_uniqueness.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2PROCAMBIGUOUS2002.
       PROCEDURE DIVISION.
       S-REF SECTION.
       P-REF.
           DISPLAY "START".
           PERFORM DUP-A.
           PERFORM UNIQ-A THRU DUP-B.
           GO TO DUP-B.
       S-ONE SECTION.
       DUP-A.
           DISPLAY "ONE-A".
       UNIQ-A.
           DISPLAY "ONE-UNIQ".
       DUP-B.
           DISPLAY "ONE-B".
           STOP RUN.
       S-TWO SECTION.
       DUP-A.
           DISPLAY "TWO-A".
       DUP-B.
           DISPLAY "TWO-B".
           STOP RUN.
*>--- test
*> id: pb6713-page-counter-qualified-by-file-name
*> rules: [SR-8.4.2.2.3-10, SR-8.4.3.15.3-2]
*> portable: unverified
*>---
      *> kb/Work PB6713 - ISO 8.4.2.2.3 SR10: the qualifier of PAGE-COUNTER shall be a report-name (1985 XIII.3.5.3 SR3). P1 is a
      *> FILE-name, so the reference is COBOL2729, worded as a file-name that cannot qualify the counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6713N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb6713n2a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE PAGE-COUNTER OF P1.
       PROCEDURE DIVISION.
           OPEN OUTPUT P1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE P1.
           STOP RUN.
