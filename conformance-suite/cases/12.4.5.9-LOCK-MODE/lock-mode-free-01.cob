*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb695_lock_mode_optional_words
*> rules: [FMT-12.4.5.9.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB695 family 3 - MODE, IS and WITH are OPTIONAL WORDS of the LOCK MODE clause.
      *> ISO 12.4.5.9.2 prints `LOCK MODE IS { MANUAL | AUTOMATIC } [ [WITH] LOCK ON [MULTIPLE]
      *> { RECORD | RECORDS } ]`. Measured on printed page 355 / folio 325: LOCK carries an underline
      *> rectangle (x 87.96-111.07 beneath a box of 86.56-112.03, 90.8% cover), and so do the second
      *> LOCK (90.8%), ON (83.5%), MULTIPLE (95.0%), MANUAL, AUTOMATIC, RECORD and RECORDS - while
      *> MODE's box 115.12-144.04, IS's 146.38-155.14 and WITH's 251.70-278.69 have NO rule anywhere
      *> in their bands. 8.3.2.4.3 therefore makes `LOCK AUTOMATIC LOCK ON RECORD` a conforming
      *> spelling; the grammar demanded MODE until family 3 and rejected it as a syntax error.
      *>
      *> EXPECTED VALUES, DERIVED: 12.4.5.9.4 GR3 - "If a physical file is open in the sharing with no
      *> other mode, the LOCK MODE clause has no effect." This program is the sole opener of the file
      *> and specifies no SHARING clause, so the clause changes nothing observable and the record
      *> written must be read back byte-for-byte: 14.9.51.4 (WRITE releases the record from the record
      *> area to the file) then 14.9.30.4 GR13 (READ makes the record available in the record area).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB695LOCKOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb695-lock-mode-ow.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               LOCK AUTOMATIC LOCK ON RECORD
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "01" TO R-KEY.
           MOVE "ABCD" TO R-VAL.
           WRITE R.
           DISPLAY "WFS=" WS-FS.
           CLOSE F.
           OPEN I-O F.
           MOVE "01" TO R-KEY.
           READ F
               INVALID KEY DISPLAY "MISSING"
               NOT INVALID KEY DISPLAY "VAL=" R-VAL
           END-READ.
           DISPLAY "RFS=" WS-FS.
           CLOSE F.
           DISPLAY "DONE".
           GOBACK.
END PROGRAM PB695LOCKOW.
*>--- test
*> id: pb755-lock-on-omitted
*> rules: [FMT-12.4.5.9.2]
*> portable: unverified
*>---
      *> ISO §2023:12.4.5.9.2 general format — ON is a REQUIRED word of the LOCK MODE clause (kb/Work PB755):
      *>   LOCK MODE IS { MANUAL | AUTOMATIC } [ [WITH] LOCK ON [MULTIPLE] { RECORD | RECORDS } ]
      *>   cite.py --check 12.4.5.9.2 "LOCK ON" -> OK §2023:12.4.5.9.2 (figure notes: `LOCK` (both occurrences),
      *>     `MANUAL`, `AUTOMATIC`, `ON`, `MULTIPLE`, `RECORD`, and `RECORDS` are underlined)
      *>   cite.py --check 5.2.2 "They are shown in uppercase and underlined in general formats" -> OK §2023:5.2.2
      *> Measured on printed page 355 / folio 325: ON's box 311.09-325.35 carries a rule at 312.52-324.43
      *> (83.5% cover). Only the outer bracket makes the whole phrase omittable and only the inner one
      *> makes MULTIPLE omittable; neither touches ON, so `WITH LOCK MULTIPLE RECORDS` is a syntax error at
      *> every edition that has the clause (below 2002 the clause itself draws COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB755N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb755n.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               LOCK MODE IS AUTOMATIC WITH LOCK MULTIPLE RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R.
          05 F-K PIC X(4).
          05 F-D PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
*>--- test
*> id: pb755_lock_on_multiple_records
*> rules: [FMT-12.4.5.9.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB755 - the LOCK MODE clause's lock phrase written OUT IN FULL, the spelling the tightening of
      *> `ON?` to `ON` must keep. ISO 12.4.5.9.2 prints `LOCK MODE IS { MANUAL | AUTOMATIC } [ [WITH] LOCK ON
      *> [MULTIPLE] { RECORD | RECORDS } ]`; ON is underlined (printed page 355 / folio 325: box 311.09-325.35,
      *> rule 312.52-324.43, 83.5% cover), so it is required (5.2.2), while WITH is plain and MULTIPLE is
      *> bracketed. This program writes every word; the WITH-omitted spelling is pinned by
      *> 2002/pb695_lock_mode_optional_words, and the ON-omitted one is negative/pb755-lock-on-omitted.
      *> 12.4.5.9.3 SR2 - "The MULTIPLE phrase shall not be specified for a file described with sequential
      *> organization or sequential access mode" - so the file is INDEXED with DYNAMIC access.
      *>
      *> EXPECTED VALUES, DERIVED: 12.4.5.9.4 GR3 - "If a physical file is open in the sharing with no
      *> other mode, the LOCK MODE clause has no effect." This program is the sole opener of the file and
      *> specifies no SHARING clause, so the clause changes nothing observable: 14.9.51.4 (WRITE releases
      *> the record to the file, status 00) then 14.9.30.4 (READ by key makes it available in the record
      *> area) - the record written is read back byte for byte.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB755LOCKON.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb755-lock-on.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "07" TO R-KEY.
           MOVE "WXYZ" TO R-VAL.
           WRITE R.
           DISPLAY "WFS=" WS-FS.
           CLOSE F.
           OPEN I-O F.
           MOVE "07" TO R-KEY.
           READ F
               INVALID KEY DISPLAY "MISSING"
               NOT INVALID KEY DISPLAY "VAL=" R-VAL
           END-READ.
           DISPLAY "RFS=" WS-FS.
           CLOSE F.
           DISPLAY "DONE".
           GOBACK.
END PROGRAM PB755LOCKON.
*>--- test
*> id: pb3794_multiple_data_item_lock_on_multiple
*> rules: [FMT-12.4.5.9.2, SR-8.3.2.1-3]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3794 - a data item named MULTIPLE in a program whose LOCK MODE clause writes the MULTIPLE
      *> phrase. ISO 12.4.5.9.2 prints LOCK MODE IS { MANUAL | AUTOMATIC } [ [WITH] LOCK ON [MULTIPLE]
      *> { RECORD | RECORDS } ] (cite.py: OK 12.4.5.9.2 "MULTIPLE"). 8.9 reserves MULTIPLE at COBOL-85 only, and
      *> the 2023 8.10 table lists it as the context-sensitive word of the LOCK ON phrase (cite.py: OK 8.10
      *> "| MULTIPLE | LOCK ON phrase |"), so 8.3.2.1 3) - "Context-sensitive words may be used as user-defined
      *> words and system-names in contexts other than the language construct in which they are defined" -
      *> admits the declaration, and 8.10 makes the word in the phrase the keyword. The leg that fails: the
      *> reservation gate retypes every MULTIPLE of a program that declares one, and the lock phrase's keyword
      *> position, spelling only the token, was refused with "unexpected 'MULTIPLE'" at 2002, 2014 and 2023.
      *> 12.4.5.9.3 SR2 bars the MULTIPLE phrase for sequential organization or access, so the file is INDEXED
      *> with DYNAMIC access.
      *>
      *> EXPECTED VALUES, DERIVED: 12.4.5.9.4 GR3 - the clause has no effect on a file open in the sharing with
      *> no other mode, and this program is the file's sole opener with no SHARING clause, so the record written
      *> (14.9.51.4, status 00) is read back by key (14.9.30.4, status 00) unchanged; the data item MULTIPLE starts
      *> at its VALUE 4 and the ADD makes it 5 (14.9.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3794MULT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb3794-multiple.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC X(2).
       01 MULTIPLE PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "07" TO R-KEY.
           MOVE "WXYZ" TO R-VAL.
           WRITE R.
           DISPLAY "WFS=" WS-FS.
           CLOSE F.
           OPEN I-O F.
           MOVE "07" TO R-KEY.
           READ F
               INVALID KEY DISPLAY "MISSING"
               NOT INVALID KEY DISPLAY "VAL=" R-VAL
           END-READ.
           DISPLAY "RFS=" WS-FS.
           CLOSE F.
           ADD 1 TO MULTIPLE.
           DISPLAY "MULTIPLE=" MULTIPLE.
           GOBACK.
END PROGRAM PB3794MULT.
*>--- test
*> id: apply-commit-lock-mode
*> rules: [SR-12.4.5.9.3-1, SR-9.1.16-p6]
*> portable: unverified
*>---
*> THE WITNESS FOR SR-12.4.5.9.3-1.
*> THE RULE (ISO 12.4.5.9.3 SR1): "This clause shall not be specified for a file that is the subject of an
*> APPLY COMMIT clause for which there is an implicit LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS
*> applied automatically, including for sequential files."
*> SINCE kb/Work PB3338 THE ANTECEDENT IS REACHABLE: the APPLY COMMIT clause (Annex A.4.3 item 2) is accepted for
*> a RELATIVE or INDEXED file, so this program, written in the rule's OWN forbidden shape over a RELATIVE file, is
*> refused by the rule itself (COBOL2974, DataBinder.ScreenApplyCommitSubject) in the strict lane and under
*> --permissive alike (ApplyCommitSubjectRuleTests). Until PB3338 the row was recorded CONFORMS as vacuously
*> satisfied (kb/Work PB371, owner 2026-09-02) and this fixture pinned the clause's decline. The file here is
*> RELATIVE; the rule is the same for a SEQUENTIAL file, which APPLY COMMIT admits too (kb/Work PB3340).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCLOCKM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apclockm.dat"
               ORGANIZATION IS RELATIVE
               LOCK MODE IS AUTOMATIC.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: lock-mode-multiple-sequential
*> rules: [SR-12.4.5.9.3-2]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "f.dat" ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN. STOP RUN.
