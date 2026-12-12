*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb756-alternate-record-omitted
*> rules: [FMT-12.4.5.6.2]
*> portable: unverified
*>---
      *> ISO §2023:12.4.5.6.2 general format — RECORD is a REQUIRED word of the ALTERNATE RECORD KEY clause
      *> (kb/Work PB756):
      *>   ALTERNATE RECORD KEY IS { data-name-1 | record-key-name-1 SOURCE IS { data-name-2 } … } …
      *>   cite.py --check 12.4.5.6.2 "ALTERNATE RECORD KEY" -> OK §2023:12.4.5.6.2 (figure notes: `ALTERNATE`,
      *>     `RECORD`, `SOURCE`, `DUPLICATES`, and `SUPPRESS` are underlined; `KEY`, `IS`, `WITH`, and
      *>     `WHEN` are not)
      *>   cite.py --check 5.2.2 "They are shown in uppercase and underlined in general formats" -> OK §2023:5.2.2
      *> Measured on printed page 350 / folio 320: RECORD's box 131.86-171.34 carries a rule at
      *> 133.25-170.36 (94.0% cover). KEY and IS are optional words, RECORD is not, so `ALTERNATE KEY IS`
      *> is a syntax error at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB756N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb756n.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-K
               ALTERNATE KEY IS F-D.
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
*> id: pb1099-record-key-source-85
*> rules: [FMT-12.4.5.6.2, FMT-12.4.5.12.2]
*> portable: unverified
*>---
      *> kb/Work PB1099 Q1 - ANSI X3.23-1985 prints RECORD KEY IS data-name-1 and ALTERNATE RECORD KEY IS
      *> data-name-1 only; the second key form, record-key-name-1 SOURCE IS { data-name-2 } ... (ISO
      *> 12.4.5.12.2 / 12.4.5.6.2), is a post-1985 form on the provisional 2002 edge (VCR row 7.36, derived:
      *> Annex E lists no 2014->2023 change for it, and the 2002/2014 split is not derivable in-repo). Both
      *> clauses share the one grammar rule and the one gate, so each SOURCE phrase draws COBOL0900 at 85;
      *> the positive is the suite test pb1099_record_key_source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1099N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-IX ASSIGN TO "pb1099n.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-COMPOSITE SOURCE IS F-K1 F-K2
               ALTERNATE RECORD KEY IS F-ALT SOURCE IS F-D
                   WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD F-IX.
       01 F-REC.
          05 F-K1 PIC X(2).
          05 F-K2 PIC X(2).
          05 F-D  PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F-IX
           CLOSE F-IX
           STOP RUN.
*>--- test
*> id: pb354-alternate-key-occurs
*> rules: [SR-12.4.5.6.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.6.3 SR1 - "Data-name-1 and data-name-2 shall not be subject to any OCCURS
*> clauses", the ALTERNATE RECORD KEY twin. The third member of the same set.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354ALOC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p354aloc.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-ALT.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(6).
   05 IX-AG.
      10 IX-ALT PIC X(4) OCCURS 2 TIMES.
   05 IX-DATA PIC X(6).
PROCEDURE DIVISION.
MAIN.
    READ IXF NEXT AT END CONTINUE END-READ
    STOP RUN.
*>--- test
*> id: pb699-alternate-key-occurs-entry-only
*> rules: [SR-12.4.5.6.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.6.3 SR1 - "Data-name-1 and data-name-2 shall not be subject to any OCCURS
*> clauses", the ALTERNATE RECORD KEY twin. Entry-only: OPEN and CLOSE are the whole procedure
*> division, so no keyed verb ever names the file (kb/Work PB699). The prime key here is LEGAL, which
*> is what makes this the alternate clause's own witness rather than a second copy of the prime one.
IDENTIFICATION DIVISION.
PROGRAM-ID. P699AKO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p699ako.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-ALT.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(3).
   05 IX-AG.
      10 IX-ALT PIC X(4) OCCURS 2 TIMES.
   05 IX-DATA PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT IXF
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb699-alternate-key-outside-record
*> rules: [SR-12.4.5.6.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.6.3 SR2 - "Data-name-1 and data-name-2 shall be defined as a data item of
*> category alphanumeric or national within a record description entry associated with the file-name
*> to which the ALTERNATE RECORD KEY clause is subordinate." An unresolvable or out-of-record
*> alternate key used to be DROPPED SILENTLY from the resolved key list, so the file was built with
*> fewer access paths than the entry declared and no diagnostic said so (kb/Work PB699).
IDENTIFICATION DIVISION.
PROGRAM-ID. P699AKX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "p699akx.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS WS-OUTSIDE.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(3).
   05 IX-DATA PIC X(10).
WORKING-STORAGE SECTION.
01 WS-OUTSIDE PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT IXF
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb743-alternate-key-numeric
*> rules: [SR-12.4.5.6.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.6.3 SR2, the CATEGORY arm - "Data-name-1 and data-name-2 shall be defined as
*> a data item of category alphanumeric or national within a record description entry associated with
*> the file-name to which the ALTERNATE RECORD KEY clause is subordinate."
*> The ALTERNATE twin, and it must ship WITH the prime one: the compiler already wrote a category
*> screen for the RELATIVE key (12.4.5.13.3 SR2, an unsigned integer) and for neither record key -
*> one member of a rule set written down is exactly where the missing members hide (kb/Work PB743).
*> The prime key here is legal, so the only rejection is the alternate clause's.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB743AKNUM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb743aknum.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-ALT.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(5).
   05 IX-ALT PIC 9(3).
   05 IX-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT IXF
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb850-alternate-key-national-edited
*> rules: [SR-12.4.5.6.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.6.3 SR2: "Data-name-1 and data-name-2 shall be defined as a data item of
*> category alphanumeric or national". PIC NN0NN is category NATIONAL-EDITED (8.5.2.11), a category
*> of its own in 8.5.2.1 Table 2, so it is not "of category national" and SR2 refuses it as an
*> ALTERNATE RECORD KEY. The model carries it as PicCategory.National with an edit mask; the screen
*> read the category alone and accepted it (kb/Work PB850).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB850AKNE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb850akne.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(5).
   05 IX-ALT PIC NN0NN.
   05 IX-DATA PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF
    CLOSE IXF
    STOP RUN.
*>--- test
*> id: pb1073-alternate-key-dynamic-length-item
*> rules: [SR-12.4.5.6.3-3]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.6.3 SR3 - "Data-name-1 and data-name-2 shall not reference a variable-length
*> data item." The ALTERNATE RECORD KEY twin of 12.4.5.12.3 SR3: IX-ALT is a dynamic-length elementary
*> item (8.5.1.11.1: "a dynamic-capacity table or a dynamic-length elementary item"). It is the LAST
*> item of the record, after the prime key, so the minimum-record-size rule (SR5) has nothing to say
*> and SR3 is the only rule the program breaks (kb/Work PB1073). DYNAMIC LENGTH is a COBOL-2014
*> introduction, so the rule is exercised from 2014 up.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1073ALTDYN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb1073altdyn.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(5).
   05 IX-DATA PIC X(2).
   05 IX-ALT PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
*>--- test
*> id: pb1073_dynamic_length_member_not_a_key_2014
*> rules: [SR-12.4.5.6.3-3, SR-12.4.5.12.3-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2023 12.4.5.12.3 SR3 and 12.4.5.6.3 SR3 - the LEGAL twin of the pb1073-*
      *> dynamic-length negatives (kb/Work PB1073): "Data-name-1 and data-name-2 shall not reference
      *> a variable-length data item" forbids a dynamic-length item AS A KEY and says nothing about
      *> one elsewhere in the record, and 8.5.1.10.3 admits a dynamic-length elementary item
      *> "within the record they are subordinate to". This program is the over-rejection guard - the screen must read the
      *> KEY operand's own attribute and not the record's: the prime key IX-KEY (bytes 1-4) and the
      *> alternate key IX-ALT (bytes 5-6) both PRECEDE the dynamic-length member IX-NOTE, so they
      *> keep a fixed position and a fixed length, and the file binds and runs.
      *> DERIVATION - the expected lines follow from the rules, nothing from the compiler:
      *>  - 9.1.8.2: a sequential READ NEXT on an indexed file is ascending on the key of reference,
      *>    the prime key by default (14.9.30.4 GR31): the records written ZZZZ then AAAA are read
      *>    AAAA, ZZZZ.
      *>  - 14.9.30.4 GR30 and GR32: READ KEY IS IX-ALT returns the record whose IX-ALT equals the
      *>    value moved in; "QQ" was written to the record whose prime key is ZZZZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1073DYNMEMBER2014.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb1073dyn-ix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY PIC X(4).
          05 IX-ALT PIC X(2).
          05 IX-NOTE PIC X DYNAMIC LENGTH.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF.
           MOVE "ZZZZ" TO IX-KEY.
           MOVE "QQ" TO IX-ALT.
           MOVE "LAST" TO IX-NOTE.
           WRITE IX-REC.
           MOVE "AAAA" TO IX-KEY.
           MOVE "RR" TO IX-ALT.
           MOVE "FIRST" TO IX-NOTE.
           WRITE IX-REC.
           CLOSE IXF.
           OPEN INPUT IXF.
           PERFORM UNTIL WS-EOF = 1
               READ IXF NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY IX-KEY " " IX-ALT " " IX-NOTE
               END-READ
           END-PERFORM.
           MOVE "QQ" TO IX-ALT.
           READ IXF KEY IS IX-ALT
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "ALT QQ=" IX-KEY
           END-READ.
           CLOSE IXF.
           GOBACK.
END PROGRAM PB1073DYNMEMBER2014.
*>--- test
*> id: pb1073-alternate-key-at-another-alternate-position
*> rules: [SR-12.4.5.6.3-4]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.6.3 SR4 - "Data-name-1 shall not reference an item whose leftmost byte
*> position corresponds to the leftmost byte position of the prime record key, or of another
*> alternate record key." The SECOND alternate key (IX-G1) begins where the FIRST one (IX-GRP, a
*> group whose first subordinate it is) begins, byte 5 of the record, while the prime key at byte 1
*> is not involved. The rule is stated about every alternate key and counts every OTHER alternate
*> key as the one it may not coincide with, so BOTH clauses are in violation and each names the
*> other (kb/Work PB1073).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1073ALTALT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb1073altalt.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-GRP WITH DUPLICATES
        ALTERNATE RECORD KEY IS IX-G1 WITH DUPLICATES.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(4).
   05 IX-GRP.
      10 IX-G1 PIC X(2).
      10 IX-G2 PIC X(2).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
*>--- test
*> id: pb1073-alternate-key-at-prime-key-position
*> rules: [SR-12.4.5.6.3-4]
*> portable: unverified
*>---
*> ISO 1989:2023 12.4.5.6.3 SR4 - "Data-name-1 shall not reference an item whose leftmost byte
*> position corresponds to the leftmost byte position of the prime record key, or of another
*> alternate record key. This restriction does not apply in the case where either key is specified
*> using the SOURCE phrase." Neither key here uses SOURCE. The alternate key IX-G1 is the FIRST
*> subordinate of the group IX-KEY, which is the prime key, so both begin at byte 1 of the record
*> although they are different data items of different lengths: the rule compares POSITIONS, not
*> names (kb/Work PB1073). A second ALTERNATE RECORD KEY at byte 5 is legal and must not be reported,
*> which is why the diagnostic is expected exactly once and names IX-G1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1073ALTPRIME.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "pb1073altprime.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-G1 WITH DUPLICATES
        ALTERNATE RECORD KEY IS IX-A2 WITH DUPLICATES.
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY.
      10 IX-G1 PIC X(2).
      10 IX-G2 PIC X(2).
   05 IX-A2 PIC X(2).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
*>--- test
*> id: pb1025_key_after_dynamic_member
*> rules: [SR-12.4.5.6.3-5, SR-12.4.5.12.3-4]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1025 - a SORT key and an indexed RECORD KEY / ALTERNATE
      *> RECORD KEY that FOLLOW a dynamic-length item. The record is held
      *> as its contiguous image (ISO 8.5.1.11.2), so each key's byte
      *> positions move with the current length of NM; 14.9.40.3 SR6 g)
      *> and 12.4.5.12.3 SR4 / 12.4.5.6.3 SR5 admit the key because the
      *> trailing FILLER keeps its furthest reach (NM at its LIMIT 10 plus
      *> the key) within the minimum record size (13.18.43.4 GR9: NM at
      *> zero length, so 22 / 23 bytes). The NM lengths are chosen so a
      *> key sliced at its FIXED-run offset would read NM's characters
      *> and order the records 30 / 20 / 10 - the expected order below
      *> is the key's own (14.9.40.4 GR8; 14.9.30.4 GR32; 14.9.41.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1025-KEY-AFTER-DYN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb1025.srt".
           SELECT XF ASSIGN TO "pb1025.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK
               ALTERNATE RECORD KEY IS XA WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR.
          05 SN PIC X DYNAMIC LENGTH LIMIT 10.
          05 SK PIC 9(2).
          05 FILLER PIC X(20).
       FD XF.
       01 XR.
          05 XN PIC X DYNAMIC LENGTH LIMIT 10.
          05 XK PIC X(2).
          05 XA PIC X(1).
          05 XF-REST PIC X(20).
       WORKING-STORAGE SECTION.
       01 EOF-F PIC X VALUE "N".
       PROCEDURE DIVISION.
       P0.
           SORT SF ASCENDING SK
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT.
           OPEN OUTPUT XF.
           MOVE "CCCCC" TO XN. MOVE "20" TO XK. MOVE "Q" TO XA.
           WRITE XR.
           MOVE "A" TO XN. MOVE "30" TO XK. MOVE "P" TO XA.
           WRITE XR.
           MOVE "BBB" TO XN. MOVE "10" TO XK. MOVE "R" TO XA.
           WRITE XR.
           CLOSE XF.
           OPEN INPUT XF.
           MOVE "N" TO EOF-F.
           PERFORM UNTIL EOF-F = "Y"
               READ XF NEXT AT END MOVE "Y" TO EOF-F
               NOT AT END DISPLAY "IX " XK " " XA " [" XN "]"
               END-READ
           END-PERFORM.
           MOVE "ZZZZZZZZ" TO XN.
           MOVE "20" TO XK.
           READ XF KEY IS XK INVALID KEY DISPLAY "NO 20"
               NOT INVALID KEY DISPLAY "KEY " XK " [" XN "]"
           END-READ.
           MOVE "R" TO XA.
           READ XF KEY IS XA INVALID KEY DISPLAY "NO R"
               NOT INVALID KEY DISPLAY "ALT " XK " " XA " [" XN "]"
           END-READ.
           MOVE "P" TO XA.
           START XF KEY IS = XA INVALID KEY DISPLAY "NO P"
           END-START.
           MOVE "N" TO EOF-F.
           PERFORM UNTIL EOF-F = "Y"
               READ XF NEXT AT END MOVE "Y" TO EOF-F
               NOT AT END DISPLAY "BY-ALT " XA " " XK " [" XN "]"
               END-READ
           END-PERFORM.
           CLOSE XF.
           GOBACK.
       P-IN.
           MOVE "CCCCC" TO SN. MOVE 20 TO SK. RELEASE SR.
           MOVE "A" TO SN. MOVE 30 TO SK. RELEASE SR.
           MOVE "BBB" TO SN. MOVE 10 TO SK. RELEASE SR.
       P-OUT.
           PERFORM UNTIL EOF-F = "Y"
               RETURN SF AT END MOVE "Y" TO EOF-F
               NOT AT END DISPLAY "SORT " SK " [" SN "]"
               END-RETURN
           END-PERFORM.
END PROGRAM PB1025-KEY-AFTER-DYN.
