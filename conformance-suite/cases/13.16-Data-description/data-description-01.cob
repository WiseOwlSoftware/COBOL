      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3373-data-entry-signed-and-concatenated-run
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3373 - a word run among the clauses of the CLOSED ISO 13.16.2 Format 1 general format
      *> is refused BY NAME, quoting its first word (pb487-unrecognized-data-clause), whatever literals the
      *> run holds.  A sign-led numeric literal (ISO 8.3.3.3.2 2)) and a concatenation expression (ISO
      *> 8.8.3.3 3): "equivalent to a literal of the same class and value") are literals of more than one
      *> token; the run's tail once held only one-token literals, so FOO -1 ended at the sign with a bare
      *> "COBOL0307: unexpected '-'. A period may be missing ..." where no period is missing, and FOO
      *> "A" & "B" ended at the ampersand the same way.  The run holds every literal but the reserved
      *> words now, so the entry draws the one refusal, COBOL1941 naming FOO, at every edition:
      *> nothing below the error production is diagnosed, so the 2002 concatenation adds nothing at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3373DR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(3) FOO -1 "A" & "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3373DR".
           STOP RUN.
      *>--- test
      *> id: pb3390-data-entry-level-number-after-run
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3390 - ISO 8.3.2.2.13: "A level-number, expressed as a one-digit or two-digit
      *> number". W-X's entry ends at a foreign word FOO with its separator period forgotten, and the
      *> next line opens W-Y's entry at level-number 05. The data division's error production used to
      *> take the integer into its run, so FOO 05 W-Y was ONE foreign clause and W-Y's PICTURE was
      *> reported as W-X's second (COBOL2423). Its run now holds no unsigned integer, since the
      *> next entry's level-number may follow these lists: the missing period is the diagnosis, at 05. FOO is refused
      *> too, by name, in a report of its own (PB4301: it is no clause whichever way the period goes).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3390LN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X FOO
       05 W-Y PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3390LN".
           STOP RUN.
      *>--- test
      *> id: pb3391-data-entry-picture-locale-word
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3391 - the CLOSED ISO 13.16.2 Format 1 general format of the data description
      *> entry prints no clause FOO. After PIC X, FOO SIZE 3 has the shape of the PICTURE clause's
      *> LOCALE phrase, which is recognized by the TEXT of its word: the word run FOO cannot continue
      *> at the reserved word SIZE, the LOCALE phrase was the one reading left, and its word test
      *> refused FOO, so the parse used to stop at a bare COBOL0001 "cannot parse construct near
      *> 'FOO'" and then refused SIZE as well. FOO is now refused BY NAME in the data description
      *> entry's format (COBOL1941), the one diagnostic, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3391DE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X FOO SIZE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3391DE".
           STOP RUN.
      *>--- test
      *> id: pb4645-clause-word-after-an-entry-name
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4645.  The 13.16.2 Format 1 general format (cite.py --check 13.16.2 "level-number" -> OK) is a closed
      *> list: after the entry-name W-A, MOVE is no clause of it, so the entry is refused by name (COBOL1941).  The entry
      *> carries no clause before MOVE, so the parse died looking ahead from the entry's start, before W-A was attached to
      *> it, and the refusal named no entry; the same word after a PIC clause (pb2533-data-entry-reserved-word-clause) named
      *> 'W-A'.  The sentence now names the entry the user wrote.  Refused at every edition: MOVE is reserved in all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4645.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A MOVE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4646-dangling-level-number-before-section-header
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4646.  The 13.16.2 Format 1 general format (cite.py --check 13.16.2 "level-number" -> OK) ends
      *> its entry with a separator period.  Here the entry is a level-number and nothing else, its period forgotten,
      *> and the next line opens the LINKAGE SECTION.  LINKAGE is a reserved word (8.9), so after PB4604 the slot
      *> where an entry-name is due drew COBOL0901 "reserved word ... user-defined word" at it; but the word and the
      *> one after it, LINKAGE SECTION, are exactly what the grammar allows after the entry's period, so the fault is
      *> the missing period (COBOL0307), as for every other word that begins what follows the entry.  Refused at every
      *> edition: the LINKAGE SECTION is a 1985 construct.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4646.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X.
       01
       LINKAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4706-dangling-level-number-before-procedure-division
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4706.  The 13.16.2 general format (cite.py --check 13.16.2 "level-number" -> OK) ends its entry with a
      *> separator period.  The entry here is a level-number and nothing else, its period forgotten, and the next line is the
      *> PROCEDURE DIVISION header.  PROCEDURE was read as the entry-name, so DIVISION drew COBOL1941 "for 'PROCEDURE'" and
      *> MAIN-PARA a second report; 8.3.2.1 1) keeps a reserved word out of the slot, so the fault is the one missing period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4706A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X.
       01
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4706-entry-name-before-local-storage-section
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4706.  From 2002 LOCAL-STORAGE is reserved and the LOCAL-STORAGE SECTION may follow the working-storage
      *> section, so the two words after the level-number are the header a forgotten period ran into, not an entry named
      *> LOCAL-STORAGE (COBOL1941 at SECTION).  At 85 the word is a user word and no such section exists (the next case).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4706C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOCAL-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4706-header-after-a-user-word-at-85
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4706.  At 85 LOCAL-STORAGE is a user-defined word and the format has no such section, so no period helps: the
      *> word is the entry-name and SECTION is the fault.  A header is no clause: the report is the plain one at SECTION, never
      *> COBOL1941 "'SECTION' is not a clause ... for 'LOCAL-STORAGE'".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4706D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOCAL-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4706-header-keyword-after-an-entrys-clause
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4706.  The sibling of the name slot: the entry has its clause and lacks only its period.  From 2002
      *> LOCAL-STORAGE is reserved, and the header is what the period lets follow, so it is the missing period and no reserved
      *> word written as a name (COBOL0901).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4706E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X
       LOCAL-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4706-reserved-procedure-as-an-entry-name
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4706.  8.3.2.1 1) "Reserved words shall not be used as user-defined words or system-names" and 8.9 reserves
      *> PROCEDURE at every edition, so an entry-name PROCEDURE is refused.  The grammar held a dataName alternative for it,
      *> which accepted this program; the NC205A item it was kept for continues on its next line as one word, PROCEDUREDIVISION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4706B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PROCEDURE PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4706-section-out-of-place-after-a-level-number
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4706.  FILE SECTION cannot follow the working-storage section (13.2), so no period lets it follow: not the
      *> missing-period report.  And the word begins a header, so it is no reserved word written as a name: not COBOL0901.
      *> It is the report FILE SECTION draws after a complete entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4706F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4706-user-word-section-after-a-level-number
      *> rules: [FMT-13.16.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4706.  A user word and SECTION after the level-number: the data division holds no user-named section, so no
      *> period lets it follow, and SECTION is no clause: not COBOL1941 "'SECTION' is not a clause ... for 'MAIN'".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4706G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01
       MAIN SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
