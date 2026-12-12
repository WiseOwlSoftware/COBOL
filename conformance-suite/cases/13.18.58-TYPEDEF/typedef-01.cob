      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c34_typedef_format_spellings
      *> rules: [FMT-13.18.58.2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.58.2 format — IS TYPEDEF [STRONG]: every spelling
      *> General format: "IS TYPEDEF [ STRONG ]" (TYPEDEF and STRONG
      *>   underlined,
      *> IS not underlined: IS is optional, STRONG is optional).
      *> cite.py --check 13.18.58.2 "TYPEDEF" -> OK §2023:13.18.58.2
      *>   (General format)
      *>   IS <u>TYPEDEF</u> [ <u>STRONG</u> ]
      *> cite.py --check 13.18.58.3 "If the subject of the entry is an
      *>   elementary item, the STRONG phrase shall not be specified"
      *>   -> OK §2023:13.18.58.3 SR1 (Syntax rules)
      *> cite.py --check 13.18.58.4 "If the TYPEDEF clause is
      *>   specified, the
      *>   data description entry is a type declaration" -> OK
      *>     §2023:13.18.58.4 GR1
      *> The four spellings the format admits -- TYPEDEF, IS TYPEDEF,
      *> TYPEDEF STRONG, IS TYPEDEF STRONG -- each declare a type
      *>   (STRONG only
      *> on groups, SR1), and each type is then used by a TYPE clause.
      *>   Every
      *> spelling must compile, and each declaration must be a TYPE
      *>   (not a
      *> data item): V1..V4 take their descriptions from T1..T4.
      *> DERIVATION:
      *>  V1 TYPE T1 (TYPEDEF, PIC 9)         MOVE 7        -> V1=7
      *>  V2 TYPE T2 (IS TYPEDEF, PIC X(3))   MOVE "ABC"    -> V2=ABC
      *>  V3 TYPE T3 (TYPEDEF STRONG group F 9(2), H X)
      *>     F=42, H="Z"                                    -> V3=42Z
      *>  V4 TYPE T4 (IS TYPEDEF STRONG group G X(2))
      *>     G="QR"                                         -> V4=QR
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C34G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF PIC 9.
       01  T2 IS TYPEDEF PIC X(3).
       01  T3 TYPEDEF STRONG.
           05  F           PIC 9(2).
           05  H           PIC X.
       01  T4 IS TYPEDEF STRONG.
           05  G           PIC X(2).
       01  V1 TYPE T1.
       01  V2 TYPE T2.
       01  V3 TYPE T3.
       01  V4 TYPE T4.
       PROCEDURE DIVISION.
           MOVE 7 TO V1.
           MOVE "ABC" TO V2.
           MOVE 42 TO F OF V3.
           MOVE "Z" TO H OF V3.
           MOVE "QR" TO G OF V4.
           DISPLAY "V1=" V1.
           DISPLAY "V2=" V2.
           DISPLAY "V3=" V3.
           DISPLAY "V4=" V4.
           GOBACK.
       END PROGRAM L1C34G.
      *>--- test
      *> id: pb4958-typedef-clause-with-an-item-named-typedef
      *> rules: [FMT-13.18.58.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4958 - at COBOL-85, where 8.9 leaves TYPEDEF free, a data item named
      *> TYPEDEF is a user-defined word, and the TYPEDEF clause (§2023:13.18.58), a COBOL-2002
      *> construct, draws the same named edition refusal COBOL0900 as without the item.
      *> The reservation gate retypes the declared free word to a user-defined word; in T's
      *> entry that reading leaves TYPEDEF no clause of the data description entry, so the
      *> gate gives the token back its keyword (kb/Work PB4958). Fails if the entry draws
      *> COBOL1941 "'TYPEDEF' is not a clause".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4958T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TYPEDEF PIC X.
       01 T TYPEDEF PIC X.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb1906-typedef-member-without-group
      *> rules: [GR-13.18.58.4-1]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.58.4 GR1 - "The data-names of the items described
      *> in these subordinate entries may be referenced only as
      *> subordinate items of groups defined using the type-name ...
      *> If there is no such group, any reference to a name that is the
      *> same as a data-name in the subordinate entry is a reference to
      *> another resource, if there is another resource with that name,
      *> or is an invalid reference."  No entry here is described with
      *> TYPE T and nothing else is named M, so MOVE "A" TO M is an
      *> invalid reference (§2023:8.4.2.1). Expected: COBOL1639 naming M as a
      *> member of the type declaration T - never "not defined", since
      *> the TYPEDEF entry declares it (kb/Work PB1906).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1906TM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF.
          05 M PIC X(5).
       01 W PIC X(5).
       PROCEDURE DIVISION.
           MOVE "A" TO W
           MOVE "A" TO M
           DISPLAY W
           STOP RUN.
      *>--- test
      *> id: l1-typedef-name-no-storage
      *> rules: [GR-13.18.58.4-2]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.58.4 GR2 — "A type declaration has no storage
      *> associated with it."  T is a type declaration: a type is a
      *> "template that contains all the characteristics of a data item"
      *> (§2023:3.174, §2023:8.5.3.1), not a data item, so T names no storage.
      *> The receiving operand of MOVE "A" TO T therefore identifies no
      *> data item to receive the value, and §2023:8.4.2.1 ("In order to use
      *> a resource, a statement shall contain a reference that uniquely
      *> identifies that resource") makes the statement invalid.
      *> Control in the same source: V, described with TYPE T, IS a data
      *> item with its own storage (§2023:13.18.58.4 GR3), and MOVE "A" TO V
      *> is legal - only the reference to T may be diagnosed.
      *> Expected diagnostic: COBOL1639 undefined-reference (the
      *> adjudicator's probe td06storage of the same shape).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TDS01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF PIC X(5).
       01 V TYPE T.
       PROCEDURE DIVISION.
           MOVE "A" TO V
           MOVE "A" TO T
           DISPLAY V
           STOP RUN.
      *>--- test
      *> id: pb153-typedef-strong-elementary
      *> rules: [SR-13.18.58.3-1]
      *> portable: unverified
      *>---
      *> ISO 8.5.3.1: "Elementary type definitions shall not be
      *> specified with the STRONG phrase." - with 8.5.3.3, "The only
      *> kind of items that may be strongly typed are group items."
      *> UNENFORCED until kb/Work PB153, and the illegal shape had
      *> already reached the corpus as the canonical witness of the
      *> version-matrix row usage-pointer-to-type-2014.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB153N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG PIC 9(3).
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: l1-typedef-external-subordinate
      *> rules: [SR-13.18.58.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.58.3 SR3 — "If the TYPEDEF clause is specified with
      *> the EXTERNAL clause, the type declaration shall be at
      *> level-number 1."  T is written with BOTH clauses on a level-05
      *> entry under the open group G, so its level-number is not 1 and
      *> the source element shall be rejected.
      *> §2023:13.16.3 SR15 ("The TYPEDEF clause may be specified only in a
      *> data description entry whose level-number is 1") and
      *> §2023:13.18.22.3 SR1 (EXTERNAL only "in level 1 data description
      *> entries ... and in level 1 type declarations") forbid the same
      *> entry; this witness pins the COMBINATION SR3 names, which
      *> pb488-typedef-subordinate (TYPEDEF without EXTERNAL) does not.
      *> Expected diagnostic: COBOL1529 type-declaration-shape
      *> (docs/DIAGNOSTICS.md: "a type declaration at the wrong level or
      *> under another entry").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TDX01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T IS TYPEDEF IS EXTERNAL PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
