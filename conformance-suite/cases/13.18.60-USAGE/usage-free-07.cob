*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3129-type-group-pointer-in-constant-record
*> rules: [SR-13.18.60.3-4]
*> portable: unverified
*>---
      *> kb/Work PB3129 review R1-1 - ISO 13.18.60.3 SR4: the INDEX, MESSAGE-TAG, OBJECT REFERENCE, POINTER,
      *> FUNCTION-POINTER, and PROGRAM-POINTER phrases "shall not be specified in a data item described with
      *> the CONSTANT RECORD clause, or in any item subordinate to a data item described with the CONSTANT
      *> RECORD clause". 13.18.57.4 GR1 codes the description of the type ST "in place of the TYPE clause",
      *> so the level-1 structured constant CR holds ST's POINTER member SP. ST is a legal STRONG type
      *> declaration (13.18.60.3 SR14 admits a pointer subordinate to one) and a strongly-typed item at
      *> level 1 is legal (13.18.57.3 SR6), so only the CONSTANT RECORD placement breaks a rule. The error
      *> names CR, the entry that carries the TYPE clause. Before the fix this compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3129CG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST IS TYPEDEF STRONG.
          05 SX PIC X(3).
          05 SP USAGE POINTER.
       01 CR CONSTANT RECORD TYPE ST.
       PROCEDURE DIVISION.
           DISPLAY SX OF CR
           STOP RUN.
*>--- test
*> id: pb3129-type-index-in-constant-record
*> rules: [SR-13.18.60.3-4]
*> portable: unverified
*>---
      *> kb/Work PB3129 review R1-1 - ISO 13.18.60.3 SR4: "The INDEX, MESSAGE-TAG, OBJECT REFERENCE,
      *> POINTER, FUNCTION-POINTER, and PROGRAM-POINTER phrases shall not be specified in a data item
      *> described with the CONSTANT RECORD clause, or in any item subordinate to a data item described
      *> with the CONSTANT RECORD clause." 13.18.57.4 GR1: "The effect of the TYPE clause is as though the
      *> data description identified by type-name-1 had been coded in place of the TYPE clause", so A is
      *> as though 05 A USAGE INDEX were written inside the CONSTANT RECORD CR (the written spelling is
      *> negative pb183-usage-index-constant-record). The type declaration IT is legal at level 1, so only
      *> the TYPE entry breaks the rule. Before the fix this compiled clean and ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3129CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IT IS TYPEDEF USAGE INDEX.
       01 CR CONSTANT RECORD.
          05 A TYPE IT.
          05 B PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY B OF CR
           STOP RUN.
*>--- test
*> id: pb3129_type_in_constant_record_ok
*> rules: [SR-13.18.60.3-4]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3129 review R1-1 - what a TYPE entry may still compose
      *> inside a CONSTANT RECORD, and where a TYPE USAGE INDEX entry may stand.
      *> 13.18.60.3 SR4 bars the INDEX, MESSAGE-TAG, OBJECT REFERENCE, POINTER,
      *> FUNCTION-POINTER, and PROGRAM-POINTER phrases "in any item subordinate
      *> to a data item described with the CONSTANT RECORD clause", and
      *> 13.18.57.4 GR1 makes a TYPE entry "as though the data description
      *> identified by type-name-1 had been coded in place of the TYPE clause".
      *> So CA (TYPE XT, PIC X(3)) and CG (TYPE GT, no barred phrase) are legal
      *> in the structured constant CR, while the same TYPE of an INDEX type is
      *> not (negative pb3129-type-index-in-constant-record). SR14's list has no
      *> INDEX phrase, so GI (TYPE IT, USAGE INDEX) at level 05 of the ordinary
      *> group G is legal: the screen asks SR4 and SR14 apart.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3129CR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XT IS TYPEDEF PIC X(3).
       01 IT IS TYPEDEF USAGE INDEX.
       01 GT IS TYPEDEF.
          05 GX PIC X(2).
          05 GN PIC 9(2).
       01 CR CONSTANT RECORD.
          05 CA TYPE XT VALUE "ABC".
          05 CG TYPE GT.
          05 CB PIC X VALUE "Z".
       01 G.
          05 GI TYPE IT.
          05 GY PIC X.
       PROCEDURE DIVISION.
           DISPLAY "CA=" CA OF CR " CB=" CB OF CR
           MOVE "Q" TO GY
           DISPLAY "GY=" GY
           GOBACK.
END PROGRAM PB3129CR.
*>--- test
*> id: pb544-usage-message-tag-in-constant-record
*> rules: [SR-13.18.60.3-4]
*> portable: unverified
*>---
      *> kb/Work PB544 — §2023:13.18.60.3 syntax rule 4's MESSAGE-TAG arm, which had no reachable subject until the
      *> phrase joined `usageKeyword` (kb/Work PB487): `05 Q USAGE MESSAGE-TAG.` used to be
      *> `COBOL0001: no viable alternative at input 'MESSAGE-TAG'`, so nothing could distinguish SR4's
      *> violation from the general format's gap, and the row stayed PARTIAL on exactly this one phrase.
      *> SR4 lists SIX phrases where the neighbouring SR14 lists five — INDEX is the difference — and the
      *> screen is written as SR14's set UNION INDEX so the difference stays structural.
      *> COBOL1726 is the SYNTAX RULE: a message tag is a bound category since kb/Work PB4740, and the screen
      *> reads its usage like its siblings'.
      *> Pinned at 2023: MESSAGE-TAG is an Annex E.2 item-25 COBOL-2023 addition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB544SR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CFG CONSTANT RECORD.
           05  Q USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb183_usage_index_in_group_ok
*> rules: [SR-13.18.60.3-4, SR-13.18.60.3-14]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB183 - THE ANTI-OVER-REJECTION PIN. NON-OPTIONAL.
      *>
      *> ISO 13.18.60.3 SR14 restricts FIVE usage phrases - "MESSAGE-TAG, OBJECT REFERENCE, POINTER,
      *> FUNCTION-POINTER, or PROGRAM-POINTER" - to level 1 or a STRONG type declaration. The
      *> NEIGHBOURING rule of the same clause, SR4, names SIX: "The INDEX, MESSAGE-TAG, OBJECT
      *> REFERENCE, POINTER, FUNCTION-POINTER, and PROGRAM-POINTER phrases shall not be specified in a
      *> data item described with the CONSTANT RECORD clause ...". INDEX is in SR4's list and NOT in
      *> SR14's, and the omission is deliberate drafting.
      *>
      *> So `05 IX USAGE INDEX.` inside an ordinary group is LEGAL COBOL and shall compile and run.
      *> This golden is the only thing standing between a future "the two lists should be unified"
      *> tidy-up and a compiler that rejects legal source - the risk that actually matters for a
      *> screen like PB183's, where over-rejection costs a user a working program and under-rejection
      *> costs only a missing diagnostic. A unit drift test asserts the same difference at the
      *> predicate level; this asserts it end to end.
      *>
      *> The index item is also USED (SET / SEARCH-free arithmetic through SET TO) so the golden
      *> cannot pass by declaring something the binder never resolved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB183IXGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 TE PIC X OCCURS 9 INDEXED BY TIX.
       01 G.
          05 GA PIC X(3) VALUE "abc".
          05 IX USAGE INDEX.
          05 GB PIC X(3) VALUE "xyz".
       01 W-N PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SET TIX TO 4.
           SET IX TO TIX.
           SET TIX TO 1.
           SET TIX TO IX.
           MOVE 0 TO W-N.
           IF TIX = 4 MOVE 1 TO W-N END-IF.
           DISPLAY "IX-ROUNDTRIP=" W-N.
           DISPLAY "GA=" GA " GB=" GB.
           GOBACK.
END PROGRAM PB183IXGRP.
*>--- test
*> id: bit-usage-numeric-pic
*> rules: [SR-13.18.60.3-5]
*> portable: unverified
*>---
*> ISO 13.18.60.4 SR5: USAGE BIT requires a boolean PICTURE (symbol 1 only).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB04.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-B PIC 9(4) USAGE BIT.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb495-inherited-usage-bit-needs-a-picture
*> rules: [SR-13.18.60.3-5]
*> portable: unverified
*>---
*> kb/Work PB495 — ISO 13.18.60.3 SR5: "An elementary data item with usage bit shall be specified only with a
*> picture character-string that describes a boolean data item." A has usage bit -- 13.18.60.4 GR1 gives it
*> the clause written on G -- and no picture character-string at all, so it satisfies no reading of SR5; and
*> usage bit is NOT among 13.16.3 SR8's picture-less usages, so a PICTURE is required rather than forbidden.
*> The written-clause spelling `05 A USAGE BIT.` has always been refused by name (COBOL0881, "an
*> elementary item with USAGE BIT requires a PICTURE clause"); the INHERITED spelling compiled clean and
*> produced a zero-length item that was dropped from the emitted record struct -- the fourth cell of the
*> 2x2 (acquisition arm x {non-boolean picture, no picture}) that the other three already covered.
*> USAGE BIT and category boolean are COBOL-2002 additions (COBOL0900 at --std 85).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB495C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE BIT.
   05 A.
PROCEDURE DIVISION.
    DISPLAY "X".
    STOP RUN.
*>--- test
*> id: pb541-report-national-at-85
*> rules: [SR-13.18.60.3-7]
*> portable: unverified
*>---
*> ⛔ THE NEGATIVE BELOW THE INTRODUCING EDITION (kb/Work PB541). §2023:13.18.60.3 SR7 admits a NATIONAL report
*> group item — conformance:cases/13.18.14-COLUMN/pb541_report_national_item is the positive — but national data itself is a
*> COBOL-2002 introduction (ISO §2023:8.5.2.10, National category), so the same entry at --std 85 is not conforming
*> COBOL-85 and the edition gate refuses it (COBOL0900).
*>
*> This is the edition-gate sweep the new SR7 screen owes: widening a usage gate from DISPLAY to
*> DISPLAY-or-NATIONAL must not let a post-85 category through an '85 compilation, and the gate fires on the
*> REPORT ITEM in its own right ("RD 'R-1' printable item …"), not merely on the working-storage item the
*> SOURCE clause names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB541RN85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb541rn85.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WN PIC N(4) VALUE N"WXYZ".
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC N(4) USAGE NATIONAL SOURCE WN.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb3280_report_national_numeric_item
*> rules: [SR-13.18.60.3-7, SR-13.18.60.3-12, GR-13.18.60.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB3280 - a numeric printable item of usage NATIONAL is legal and prints its digits.
      *> SR7: "Only the DISPLAY or NATIONAL phrase may be specified in any USAGE clause associated with a report group
      *>   item."   cite.py: OK  13.18.60.3 7)  (Syntax rules)
      *> SR12: "An elementary data item with usage national shall be described with a picture character-string that
      *>   describes a boolean, national, national-edited, numeric, or numeric-edited data item."
      *>   cite.py: OK  13.18.60.3 12)  (Syntax rules)
      *> GR1: "If the USAGE clause is specified or implied at a group level, it applies only to each elementary item in
      *>   the group."   cite.py: OK  13.18.60.4 1)  (General rules)
      *> USAGE NATIONAL is a COBOL 2002 introduction (conformance:negative/pb541-report-national-at-85 is the refused side).
      *> WA = 42, WN = -5.
      *>   DA: col 1 PIC 9(3) USAGE NATIONAL (its own clause) "042"; col 6 the DISPLAY twin "042".
      *>   DB (USAGE NATIONAL on the level 1 entry, GR1): col 1 PIC 9(3) "042"; col 6 PIC S9(3) SIGN LEADING SEPARATE
      *>     "-005" (13.18.52.3 SR2 admits usage national for the SIGN clause's subject, 13.18.52.4 GR6 a) and b) fix
      *>     the image).
      *> Before the fix the printable item's image mark admitted usage DISPLAY alone, so a national numeric item reached
      *> the line as a long and the backend refused the generated C# (CS1503) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3280RN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB3280RN.TXT".
           SELECT CHK ASSIGN TO "PB3280RN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WA      PIC 9(3)  VALUE 42.
       01  WN      PIC S9(3) VALUE -5.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 9(3) USAGE NATIONAL SOURCE WA.
           02  COLUMN 6 PIC 9(3) SOURCE WA.
       01  DB TYPE DE LINE PLUS 1 USAGE NATIONAL.
           02  COLUMN 1 PIC 9(3) SOURCE WA.
           02  COLUMN 6 PIC S9(3) SOURCE WN SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           GENERATE DB.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:10) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB3280RN.
*>--- test
*> id: pb542-move-program-pointer-sender
*> rules: [SR-13.18.60.3-8]
*> portable: unverified
*>---
      *> kb/Work PB542 - THE PROGRAM-POINTER WITNESS for ISO 13.18.60.3 SR8's closed context list. SR8 enumerates
      *> the contexts in which a program-pointer data item may be referenced explicitly, and MOVE is not among
      *> them; ISO 14.9.25.3 SR1 says the same thing from the MOVE statement's side - "The class of identifier-1
      *> or identifier-2 shall not be index, message-tag, object, or pointer" - and ISO 8.5.2.1 Table 2 puts the
      *> program-pointer category in class pointer.
      *> It exists because the row it closes had NO test of its own while the prohibition leaked: `MOVE PP TO N`
      *> escaped the binder and died in the BACKEND as a raw Roslyn `CS1503: cannot convert from
      *> 'WiseOwl.Cobol.Runtime.ProgramPointer' to 'System.Int128'`, an error naming no COBOL rule. The data-pointer
      *> twin (SR9) is witnessed by pb423-move-pointer-sender / pb423-move-pointer-receiver; this is the arm
      *> those two do not cover.
      *> reject-at names 2002 and later because USAGE PROGRAM-POINTER is post-1985 - at --std 85 the data
      *> description entry itself is refused by the edition gate, a different diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB542NEGPPMV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP              USAGE PROGRAM-POINTER.
       01 N               PIC 9(4).
       PROCEDURE DIVISION.
           MOVE PP TO N
           DISPLAY "N=" N
           STOP RUN.
*>--- test
*> id: l1-display-program-pointer-operand
*> rules: [SR-13.18.60.3-8, SR-14.9.11.3-1]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.3 SR1 — "Identifier-1 shall not reference a data item of class message-tag, object,
      *> or pointer."
      *> (cite.py --check 14.9.11.3 "Identifier-1 shall not reference a data item of class message-tag,
      *> object, or pointer." -> OK, §2023:14.9.11.3 rule 1.)
      *>
      *> DERIVED BEFORE MEASURING. §2023:8.4.3.13.4 GR1 makes a program-address-identifier "of class pointer and
      *> category program-pointer", and §2023:13.18.60.4 GR24 makes USAGE PROGRAM-POINTER a program-pointer data
      *> item. Category program-pointer is therefore CLASS POINTER, so SR1 excludes it exactly as it
      *> excludes USAGE POINTER — this is the category a fix that special-cased "USAGE POINTER" would have
      *> left printing a CLR carrier (feedback_model_the_rule_shape_not_one_case). REJECTED at 2002+
      *> (usage-program-pointer-2002; at 85 the usage gate rejects the data entry under its own rule).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY WS-PP
           STOP RUN.
*>--- test
*> id: l1-allocate-returning-program-pointer
*> rules: [SR-13.18.60.3-8, SR-14.9.3.3-3]
*> portable: unverified
*>---
*> ISO 14.9.3.3 SR3 - "Data-name-2 shall reference a data item of category data-pointer."  FORMAT-2 arm
*> (ALLOCATE data-name-1 ... RETURNING data-name-2, 14.9.3.2), and the SIBLING-CATEGORY leg: L1B satisfies
*> SR1 (it is described with the BASED clause), so the only defect is the RETURNING receiver.  L1PP is
*> category PROGRAM-POINTER - 13.18.60.4 GR24, "A data description entry that specifies the USAGE
*> PROGRAM-POINTER clause specifies a program-pointer data item" - which is a DIFFERENT category from the
*> data-pointer GR23 defines, even though both are class pointer (8.5.2).  SR3 names data-pointer exactly,
*> so a program-pointer (and, by the same reasoning, an object reference) is not admissible here.
IDENTIFICATION DIVISION.
PROGRAM-ID. L1ALC02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L1B PIC X(5) BASED.
01 L1PP USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN.
    ALLOCATE L1B RETURNING L1PP.
    STOP RUN.
