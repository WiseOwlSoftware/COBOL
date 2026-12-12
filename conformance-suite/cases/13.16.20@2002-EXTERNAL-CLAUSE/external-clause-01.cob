      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-external-complete-redefines
      *> rules: [2002-GR-13.16.20.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.20.3 GR4 - "A source element that describes an
      *> external record may contain a data description entry including
      *> the REDEFINES clause that redefines the complete external
      *> record, and this complete redefinition need not occur
      *> identically in other source elements in the run unit."
      *> G2EXR1 and G2EXR2 describe the same external record G2-SHR
      *> with one externalized name, no VALUE and 8 bytes each (the
      *> first sentence of GR4). Only G2EXR1 redefines the complete
      *> record (ALT-R); G2EXR2 describes it as one PIC X(8).
      *> §2002:13.16.20.3 GR1: "the data contained in the record is
      *> external and may be accessed within the run unit" by each.
      *> Line 1: G2EXR1 sets SR-A "WXYZ", SR-B 1234; ALT-ALL redefines
      *> all 8 bytes, so "P1 ALT WXYZ1234". Line 2: G2EXR2 sees the same
      *> 8 bytes, "P2 SEES WXYZ1234", and moves "ABCD5678". Line 3:
      *> G2EXR1 sees SR-A "ABCD", SR-B 5678 and ALT-ALL "ABCD5678".
      *> Why it can fail: the REDEFINES in one element only is refused
      *> as a description mismatch, the redefinition is given its own
      *> storage, or the two elements do not share the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G2-SHR IS EXTERNAL.
           05  SR-A PIC X(4).
           05  SR-B PIC 9(4).
       01  ALT-R REDEFINES G2-SHR.
           05  ALT-ALL PIC X(8).
       PROCEDURE DIVISION.
       P1.
           MOVE "WXYZ" TO SR-A.
           MOVE 1234 TO SR-B.
           DISPLAY "P1 ALT " ALT-ALL.
           CALL "G2EXR2".
           DISPLAY "P1 AFTER " SR-A " " SR-B " " ALT-ALL.
           GOBACK.
       END PROGRAM G2EXR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G2-SHR IS EXTERNAL.
           05  SR-X PIC X(8).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "P2 SEES " SR-X.
           MOVE "ABCD5678" TO SR-X.
           GOBACK.
       END PROGRAM G2EXR2.
      *>--- test
      *> id: pb5996-g2-external-file-records-disagree
      *> rules: [2002-GR-13.16.20.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5996 - the records of an EXTERNAL file description
      *>   are external data records: §2002:13.16.20.3 GR2b "the data
      *>   contained in all record description entries subordinate to
      *>   that file description entry is external", subject to GR4,
      *>   whose "the records shall define the same number of bytes"
      *>   (cite.py: OK on both) binds every source element that
      *>   describes them; their externalized name is the file's (GR3).
      *>   FDA5996 and FDB5996 are one compilation group and describe the
      *>   records of the external file XF at 10 and at 100 bytes, so
      *>   WiseOwl refuses the second (line 44) with COBOL7735.
      *>   §2014:13.18.22.3 GR2b and GR4 are the same text. At 85 the same
      *>   program is refused by the file description's own rule,
      *>   §1985:VII.3.8.4 GR2 (COBOL6847).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDA5996.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "XF5996.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-R PIC X(10).
       PROCEDURE DIVISION.
       P0.
           CALL "FDB5996".
           STOP RUN.
       END PROGRAM FDA5996.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDB5996.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "XF5996.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-S PIC X(100).
       PROCEDURE DIVISION.
       P1.
           EXIT PROGRAM.
       END PROGRAM FDB5996.
      *>--- test
      *> id: pb5996-g2-external-record-value-disagrees
      *> rules: [2002-GR-13.16.20.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5996 - §2002:13.16.20.3 GR4: "the VALUE clause
      *>   specification, if any, for each record name of the associated
      *>   record description entries shall be identical" (cite.py: OK).
      *>   VLA5996 and VLB5996 are one compilation group and describe the
      *>   external record EXT-V at one size with VALUE "ABCD" and VALUE
      *>   "abcd": a literal's characters are its content, so the two
      *>   specifications are not identical and WiseOwl refuses the
      *>   second (line 33) with COBOL7735. A compiler that accepts it
      *>   gives one record two initial values. §2014:13.18.22.3 GR4 is
      *>   the same text (cite.py: OK). At 2023 the rule is checked at run
      *>   time (§2023:14.8.4.3), conformance:pb1236_external_value_
      *>   literal_case_is_significant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLA5996.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-V PIC X(4) IS EXTERNAL VALUE "ABCD".
       PROCEDURE DIVISION.
       P0.
           CALL "VLB5996".
           STOP RUN.
       END PROGRAM VLA5996.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VLB5996.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-V PIC X(4) IS EXTERNAL VALUE "abcd".
       PROCEDURE DIVISION.
       P1.
           EXIT PROGRAM.
       END PROGRAM VLB5996.
      *>--- test
      *> id: g2-external-name-not-unique
      *> rules: [2002-SR-13.16.20.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.20.2 SR2 - "In the same source element, the
      *> externalized name of the subject of the entry that includes the
      *> EXTERNAL clause shall not be the same as the externalized name
      *> of any other entry that includes the EXTERNAL clause."
      *> G2-A is externalized as "G2-B" (its AS literal) and G2-B, with
      *> no AS phrase, is externalized by its own data-name
      *> (§2002:13.16.20.3 GR3: "If literal-1 is not specified, the
      *> externalized name of the file connector or record is the name
      *> specified"), so both level-1 working-storage records, each a
      *> legal EXTERNAL subject (§2002:13.16.20.2 SR1), carry the name
      *> G2-B in one source element: refused at G2-B. G2-C, with a
      *> distinct name, is legal. Why it can fail: the check compares
      *> data-names instead of externalized names, or ignores AS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXT09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G2-A PIC X(4) IS EXTERNAL AS "G2-B".
       01  G2-B PIC X(4) IS EXTERNAL.
       01  G2-C PIC X(4) IS EXTERNAL AS "G2-OTHER".
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: g2-external-strong-group
      *> rules: [2002-SR-13.16.20.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.20.2 SR4 - "The EXTERNAL clause shall not be
      *> specified for a data item of class object or pointer or for a
      *> strongly-typed group item." S-REC is described with a TYPE
      *> clause that references S-T, a type declaration specifying the
      *> STRONG phrase, so it is strongly typed (§2002:8.5.3: "A typed
      *> group item is strongly typed in any of the following cases").
      *> EXTERNAL written for S-REC is refused at its entry. COBOL-2002
      *> has no exception for an external strong type (that is a 2023
      *> addition). Why it can fail: the screen bans only object and
      *> pointer items, or accepts the item because it is a record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXT11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-T IS TYPEDEF STRONG.
           05  S-A PIC X(4).
       01  S-REC TYPE S-T IS EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
