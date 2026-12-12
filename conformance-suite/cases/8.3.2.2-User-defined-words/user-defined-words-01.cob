      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w67q-pb1500-universal-invoke-at-85
      *> rules: [GR-8.3.2.2-L4.1, GR-9.3.6-L2.6, GR-14.2.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB1405 + PB1500 + PB1064 - the edition floor of the
      *> positive goldens 2002/w67q_pb1405_universal_externalized_name,
      *> 2002/w67q_pb1500_universal_no_match and
      *> 2002/w67q_pb1064_invoke_character_channel: an INVOKE (§2023:14.9.23)
      *> through a universal object reference, resolved by the §2023:9.3.6
      *> method-invocation rules against a METHOD-ID's AS name
      *> (§2023:8.3.2.2), with its BY REFERENCE argument sharing the formal's
      *> storage (§2023:14.2.3 GR8), is object orientation - an ISO/IEC
      *> 1989:2002 introduction absent from COBOL-85, so the 85 compiler
      *> refuses the class reference and the INVOKE (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W67QN85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W67QN85C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 NM PIC X(12) VALUE "MixedExt".
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W67QN85C "NEW" RETURNING U.
           INVOKE U NM.
           STOP RUN.
       END PROGRAM W67QN85.

       IDENTIFICATION DIVISION.
       CLASS-ID. W67QN85C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M2 AS "MixedExt".
       PROCEDURE DIVISION.
           DISPLAY "M2 RAN".
       END METHOD M2.
       END OBJECT.
       END CLASS W67QN85C.
      *>--- test
      *> id: l1c06_entry_convention_oo
      *> rules: [GR-8.3.2.2-L4.2, GR-11.9.7.4-2]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:11.9.7.4 GR2 + GR4 a) b) c) ENTRY-CONVENTION — COBOL
      *>   method-name mapping, inherited convention
      *> GR2: "When COBOL is specified, the naming convention and
      *>   mapping of method-names
      *> and program-names are as specified in 8.3.2.2, User-defined
      *>   words; other aspects of
      *> the entry convention are implementor-defined."
      *>   cite.py --check 11.9.7.4 "When COBOL is specified, the naming
      *>     convention and
      *>   mapping of method-names and program-names are as specified in
      *>     8.3.2.2"
      *>   -> OK  §2023:11.9.7.4 GR2  (General rules)
      *> GR4: "When ENTRY-CONVENTION is not specified, the entry
      *>   convention used is as
      *> follows: a) If a class definition includes the INHERITS clause,
      *>   the entry
      *> convention is inherited from the first class specified in the
      *>   INHERITS clause.
      *> b) If an interface definition includes the INHERITS clause, the
      *>   entry convention
      *> is inherited from the first interface specified in the INHERITS
      *>   clause. c) In all
      *> other cases, the entry convention is COBOL."
      *>   cite.py --check 11.9.7.4 "If a class definition includes the
      *>     INHERITS clause,
      *>   the entry convention is inherited from the first class
      *>     specified in the INHERITS
      *>   clause."  -> OK  §2023:11.9.7.4 GR4  (a)
      *>   cite.py --check 11.9.7.4 "If an interface definition includes
      *>     the INHERITS
      *>   clause, the entry convention is inherited from the first
      *>     interface specified in
      *>   the INHERITS clause."  -> OK  §2023:11.9.7.4 GR4  (b)
      *>   cite.py --check 11.9.7.4 "In all other cases, the entry
      *>     convention is COBOL."
      *>   -> OK  §2023:11.9.7.4 GR4  (c)
      *>   cite.py --check 11.9.7.3 "The ENTRY-CONVENTION clause may be
      *>     specified only in a
      *>   class definition"  -> OK  §2023:11.9.7.3 SR1  (Syntax rule)
      *> §2023:8.3.2.2: method-names are externalized user-defined words and,
      *>   without an AS
      *> phrase, the implementor defines their mapping:
      *>   cite.py --check 8.3.2.2 "program-names of outermost programs,
      *>   object-class-names, function-prototype-names,
      *>     interface-names, method-names"
      *>   -> OK  §2023:8.3.2.2 1)  (User-defined words)
      *>   cite.py --check 8.3.2.2 "the implementor defines the mapping
      *>     between the
      *>   user-defined word and the corresponding name"  -> OK
      *>     §2023:8.3.2.2 2)
      *> WiseOwl COBOL's mapping (docs/CONFORMANCE.md DOC-A.1-64):
      *>   case-insensitive, i.e. the
      *> §2023:8.3.2.2 equivalence of upper- and lowercase letters in a
      *>   user-defined word.
      *> The only entry convention WiseOwl COBOL provides is COBOL, so the
      *>   observable of "the
      *> convention is COBOL" is the GR2 name mapping: a method whose
      *>   METHOD-ID is SayHi is
      *> found by the method-name literal "sayhi" / "SAYHI".
      *> Derivation of each expected line:
      *>   BASE-HI     L1C06JB states ENTRY-CONVENTION IS COBOL (GR2);
      *>     INVOKE "sayhi"
      *>               reaches METHOD-ID SayHi.
      *>   BASE-HI     the derived L1C06JD has no clause and INHERITS
      *>     FROM L1C06JB: by
      *>               GR4 a) its convention is L1C06JB's, COBOL, so
      *>                 "SAYHI" on a
      *>               L1C06JD object finds the inherited SayHi.
      *>   DER-EXTRA   likewise its OWN method Extra is found by "extra"
      *>     (GR4 a).
      *>   IF-PING     interface L1C06JIB has no clause and INHERITS
      *>     FROM L1C06JIA,
      *>               which states COBOL: GR4 b) gives COBOL, so "ping"
      *>                 invoked through
      *>               an L1C06JIB-typed reference reaches Ping of
      *>                 L1C06JC.
      *>   MAIN-END    the outermost program L1C06J has no clause: GR4
      *>     c), COBOL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06J.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C06JB
           CLASS L1C06JD
           CLASS L1C06JC
           INTERFACE L1C06JIB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE L1C06JB.
       01 OD USAGE OBJECT REFERENCE L1C06JD.
       01 OI USAGE OBJECT REFERENCE L1C06JIB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE L1C06JB "NEW" RETURNING OB.
           INVOKE OB "sayhi".
           INVOKE L1C06JD "NEW" RETURNING OD.
           INVOKE OD "SAYHI".
           INVOKE OD "extra".
           INVOKE L1C06JC "NEW" RETURNING OI.
           INVOKE OI "ping".
           DISPLAY "MAIN-END".
           GOBACK.
       END PROGRAM L1C06J.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C06JB INHERITS FROM BASE.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SayHi.
       PROCEDURE DIVISION.
           DISPLAY "BASE-HI".
       END METHOD SayHi.
       END OBJECT.
       END CLASS L1C06JB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C06JD INHERITS FROM L1C06JB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C06JB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. Extra.
       PROCEDURE DIVISION.
           DISPLAY "DER-EXTRA".
       END METHOD Extra.
       END OBJECT.
       END CLASS L1C06JD.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C06JIA.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       PROCEDURE DIVISION.
       METHOD-ID. Ping.
       PROCEDURE DIVISION.
       END METHOD Ping.
       END INTERFACE L1C06JIA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C06JIB INHERITS FROM L1C06JIA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C06JIA.
       PROCEDURE DIVISION.
       END INTERFACE L1C06JIB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C06JC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE L1C06JIB.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C06JIB.
       PROCEDURE DIVISION.
       METHOD-ID. Ping.
       PROCEDURE DIVISION.
           DISPLAY "IF-PING".
       END METHOD Ping.
       END OBJECT.
       END CLASS L1C06JC.
      *>--- test
      *> id: l1c03_level_number_as_procedure_name
      *> rules: [SR-8.3.2.2-2]
      *> accept: [85]
      *>---
      *> ISO §2023:8.3.2.2 2) — a level-number spelled as a paragraph-name
      *> and as a section-name
      *>
      *> "Within a source element, a given user-defined word may be
      *> used as only one type of user-defined word with the following
      *> exceptions: ... 2) a level-number may be the same as a
      *> paragraph-name or a section-name"
      *>   cite.py: OK  §2023:8.3.2.2 2)  (User-defined words)
      *> "With the exception of section-names, paragraph-names, and
      *> level-numbers, each user-defined word shall contain at least
      *> one basic letter or extended letter."
      *>   cite.py: OK  §2023:8.3.2.2 3)  (User-defined words)
      *>   (the all-digit procedure-names below are therefore legal)
      *>
      *> The words 01, 05, 77 and 88 are each a LEVEL-NUMBER in the
      *> data division AND a procedure-name: 05 and 88 are
      *> section-names,
      *> 01 and 77 are paragraph-names. Exception 2) makes the program
      *> legal; each word keeps both meanings.
      *>
      *> DERIVATION of each expected line (X=0, N=0 initially).
      *>   PERFORM 05  -> section 05 runs its one paragraph 01:
      *>                  X becomes 1 -> "01 RAN X=1".
      *>   PERFORM 01  -> the paragraph 01 alone: X=2 -> "01 RAN X=2".
      *>   PERFORM 88  -> section 88 runs paragraph 77: N=1; the
      *>                  level-88 condition X-TWO (VALUE 2) is true
      *>                  -> "77 RAN N=1 X-TWO".
      *>   then "END".
      *> A compiler that entered level-numbers into the procedure-name
      *> namespace would reject the program; one that confused the
      *> paragraph 01 with section 05 would change the counts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C03B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  X     PIC 9 VALUE 0.
               88  X-TWO VALUE 2.
       77  N         PIC 9 VALUE 0.
       01  X-E PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           PERFORM 05.
           PERFORM 01.
           PERFORM 88.
           DISPLAY "END".
           EXIT PROGRAM.
       05 SECTION.
       01.
           ADD 1 TO X.
           MOVE X TO X-E
           DISPLAY "01 RAN X=" X-E.
       88 SECTION.
       77.
           ADD 1 TO N.
           IF X-TWO
               MOVE N TO N-E
               DISPLAY "77 RAN N=" N-E " X-TWO"
           END-IF.
       END PROGRAM L1C03B.
      *>--- test
      *> id: pb990_user_word_types_one_per_word
      *> rules: [SR-8.3.2.2-2, SR-8.3.2.2-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB990 - ISO 8.3.2.2: "Within a source element, a given user-defined word may be used as only one type
      *> of user-defined word with the following exceptions: ... 3) the same name may be used as any of the following
      *> types of user-defined words: constant-name, data-name, property-name, record-key-name, record-name"
      *> (cite.py --check 8.3.2.2 "the same name may be used as any of the following types of user-defined words").
      *> This is the positive side of the one-type-per-word census (the refusals are the negative corpus, pb990-*):
      *>   KEYFLD - the RECORD KEY clause's record-key-name AND the data-name of the record's key item: exception 3
      *>            lets them be one word, and it is the ordinary shape of every indexed file.
      *>   H, H2  - two DECLARATIVES sections. H has a sentence after its USE sentence (the paragraph-name-OMITTED
      *>            paragraph of 14.4.3) and H2 has none: neither declares a PARAGRAPH named like its section, so the
      *>            section-name is the word's one type (the census used to find H declared as both). The omitted
      *>            paragraph-name is the 2002 relaxation (Annex F.2 item 90; PB4305, review R1-2): COBOL-85 refuses a
      *>            sentence after the USE sentence, so the golden is accepted from 2002 on.
      *>   MAIN   - a section whose paragraph is named differently.
      *> Compile + run printing OK proves none of them draws COBOL2692.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB990POS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KF ASSIGN TO "PB990KF.DAT" ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS KEYFLD.
           SELECT KF2 ASSIGN TO "PB990K2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  KF.
       01  KREC.
           05  KEYFLD PIC X(4).
           05  FILLER PIC X(4).
       FD  KF2.
       01  K2R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON KF.
           DISPLAY "H-RAN".
       H2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON KF2.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB990POS.
      *>--- test
      *> id: pb1403_letterless_words_by_type
      *> rules: [SR-8.3.2.2-3]
      *> accept: [85]
      *>---
      *> kb/Work PB1403 - ISO 8.3.2.2: "With the exception of section-names, paragraph-names, and level-numbers, each
      *> user-defined word shall contain at least one basic letter or extended letter" (cite.py --check 8.3.2.2 "each
      *> user-defined word shall contain at least one basic letter or extended letter"). This is the positive side:
      *> the three exempt types may be LETTERLESS, and a word with a letter anywhere in it is no exception at all.
      *>   1-2   - a SECTION-name with no letter; 3-4 - a PARAGRAPH-name with no letter (the level-number 01 is digits
      *>           too, and 8.3.2.2 exception 2 even lets it match a paragraph-name or section-name).
      *>   A1-2 / 42-DATA - data-names whose digits are joined to a letter: legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1403POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1-2 PIC X VALUE "A".
       01  42-DATA PIC X VALUE "B".
       PROCEDURE DIVISION.
       1-2 SECTION.
       3-4.
           DISPLAY A1-2 42-DATA
           EXIT PROGRAM.
       END PROGRAM PB1403POS.
