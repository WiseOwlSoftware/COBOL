*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb488-cond-var-class-pointer
*> rules: [SR-13.16.3-24, SR-13.18.60.3-11]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 e) / 13.18.60.3 syntax rule 11 - a data item of the class pointer
*> shall not be a conditional variable.
*>
*> kb/Work PB488: the binder accepted this and the emitter then wrote `if ((P == NULLL))` into the generated
*> C#, so the user's diagnostic was a RAW ROSLYN ERROR - `error CS0103: The name 'NULLL' does not exist in
*> the current context` - about an identifier that appears nowhere in their program. USAGE POINTER is a
*> COBOL-2002 addition, so 85 rejects it at its own introduction gate instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-CLASS-POINTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       88 P-NULL VALUE NULL.
       PROCEDURE DIVISION.
           IF P-NULL DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
*>--- test
*> id: based-redefines-conflict
*> rules: [SR-13.16.3-3]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT06.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(5).
01 B REDEFINES W PIC X(5) BASED.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb486-typedef-not-first
*> rules: [SR-13.16.3-4]
*> portable: unverified
*>---
      *> kb/Work PB486 - ISO 13.16.3 SR4 (cite.py OK): "If the TYPEDEF clause is
      *> specified, the data-name format of the entry-name clause shall also be
      *> specified and the TYPEDEF clause shall immediately follow the entry-name
      *> clause." Here TYPEDEF follows PICTURE (it used to compile and run).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB486TD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(4) IS TYPEDEF.
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO V
           DISPLAY V
           STOP RUN.
*>--- test
*> id: pb486_leading_clauses
*> rules: [SR-13.16.3-4, SR-13.18.44.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB486 - ISO 13.16.3 SR4 (cite.py OK): the REDEFINES clause and the
      *> TYPEDEF clause each "shall immediately follow the entry-name clause";
      *> "The remaining clauses may be written in any order." Written in that
      *> position they bind as declared: T is a 4-character type whose VALUE
      *> seeds V (13.18.57.4 GR1), R redefines S, and
      *> VALUE and PICTURE follow in a free order.
      *> Expected: ABCD / XYZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB486LC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF VALUE "ABCD" PIC X(4).
       01 V TYPE T.
       01 S VALUE "XYZ" PIC X(3).
       01 R REDEFINES S PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY V
           DISPLAY R
           GOBACK.
END PROGRAM PB486LC.
*>--- test
*> id: pb519-external-redefines
*> rules: [SR-13.16.3-5]
*> portable: unverified
*>---
      *> ISO 13.16.3 SR5: "The EXTERNAL clause shall not be specified in the same data description entry as
      *> the REDEFINES or BASED clause." Before the screen this compiled clean and DISPLAY A printed four
      *> SPACES: the external re-basing folded B's whole redefines class - A included - onto the run-unit
      *> cell and discarded A's VALUE (kb/Work PB519). The BASED sibling was already refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB519EXR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ABCD".
       01  B REDEFINES A IS EXTERNAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A
           STOP RUN.
*>--- test
*> id: constant-record-level
*> rules: [SR-13.16.3-6]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 SR6 - the CONSTANT RECORD clause may be specified only in data description
*> entries whose level-number is 1 (COBOL1549).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC08.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 CFG CONSTANT RECORD.
      10 CFG-TAG PIC X(4) VALUE "COBL".
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb518-global-below-level-1
*> rules: [SR-13.16.3-6, SR-13.18.27.3-1]
*> portable: unverified
*>---
      *> ISO 13.16.3 SR6: "The CONSTANT RECORD and GLOBAL clauses may be specified only in data description
      *> entries whose level-number is 1." H is level 05. Before the screen the registration scan skipped it
      *> with a `continue`: the clause was accepted and then silently annulled (kb/Work PB518).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB518GBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  H IS GLOBAL PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY H
           STOP RUN.
*>--- test
*> id: message-tag-refused-picture
*> rules: [SR-13.16.3-8]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 13.16.3 SR8 lists USAGE MESSAGE-TAG among the usages whose item has no PICTURE clause: the PICTURE
      *> clause shall not be specified for an item whose usage is message-tag.
      *> The entry writes both.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDPICTURE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDPICTURE.
*>--- test
*> id: pb3682-typedef-usage-fixed-binary-with-picture
*> rules: [SR-13.16.3-8]
*> portable: unverified
*>---
      *> kb/Work PB3682 - ISO 13.16.3 SR8: "The PICTURE clause shall not be specified for ... an item whose usage is binary-char, binary-short,
      *> binary-long, binary-double, float-short, ..." (cite.py: OK  13.16.3 8)). The member's usage is BINARY-LONG by 13.18.60.4
      *> GR1, so its PICTURE is refused in the TYPEDEF group exactly as it is in storage (COBOL0870).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF USAGE BINARY-LONG.
          05 A PIC 9.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb3682-typedef-usage-national-without-picture
*> rules: [SR-13.16.3-8]
*> portable: unverified
*>---
      *> kb/Work PB3682 - ISO 13.16.3 SR8: "For any other entry describing an elementary item, a PICTURE clause shall be specified except as
      *> indicated in Syntax rule 9" (cite.py: OK  13.16.3 8)); USAGE NATIONAL is not among the picture-less usages the rule's first
      *> sentence names, and a member takes it from its TYPEDEF group (13.18.60.4 GR1), so a member with no PICTURE is refused in
      *> the declaration.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3682G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF USAGE NATIONAL.
          05 A.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb487-picture-required-elementary
*> rules: [SR-13.16.3-8]
*> portable: unverified
*>---
      *> kb/Work PB487 - ISO 13.16.3 syntax rule 8, last sentence: "For any other entry describing an
      *> elementary item, a PICTURE clause shall be specified except as indicated in Syntax rule 9."
      *> M has nothing subordinate to it (8.5.1.3.1 makes it elementary - "The most basic subdivisions of a
      *> record, that is, those not further subdivided, are called elementary items"), carries no PICTURE, no usage from SR8's
      *> picture-less list, and no VALUE literal to imply one under SR9 - so it is nonconforming at every
      *> edition.  This rule was enforced ONLY for USAGE NATIONAL and USAGE BIT, the two usages that had a
      *> deferred-adjudication mark; every other picture-less elementary entry escaped the binder with a null
      *> PicInfo and CRASHED the compiler - an unhandled System.NullReferenceException in
      *> MoveEmitter.ConvertSource, with no diagnostic of any kind.  It needs no exotic clause to reach: this
      *> program is the whole repro.  It is now COBOL0881 (the usage-clause compatibility band, whose
      *> picture-less-usage arm this generalizes) and a recovery PicInfo, so nothing reaches the emitter
      *> without one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB487NP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M.
       01 N PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO M
           DISPLAY "SHOULD NOT COMPILE" N
           STOP RUN.
*>--- test
*> id: program-pointer-with-picture
*> rules: [SR-13.16.3-8]
*> portable: unverified
*>---
*> ISO 1989:2023 13.16.3 SR8 - the PICTURE clause shall not be specified for an item whose usage is
*> program-pointer (COBOL0881).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPP03.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP PIC X(8) USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
