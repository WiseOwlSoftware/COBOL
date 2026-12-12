      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-l77-filler-85
      *> rules: [1985-SR-VI.5.2.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.5.2.1 (cite.py: OK): "The following
      *> data clauses are required in each data description entry"
      *> Clause 2 of the list is data-name, and FILLER is not a data-
      *> name: 77 FILLER is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59244.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  FILLER PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: pb5924-l77-no-dataname-85
      *> rules: [1985-SR-VI.5.2.1-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.5.2.1 (cite.py: OK): "The following
      *> data clauses are required in each data description entry"
      *> Clause 2 of the list is data-name: a level-77 entry that omits
      *> its data-name is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59243.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: pb5924-l77-required-clauses-85
      *> rules: [1985-SR-VI.5.2.1-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.5.2.1 (cite.py: OK): "The following
      *> data clauses are required in each data description entry"
      *> Level-77 entries with level-number, data-name and PICTURE, or
      *> USAGE IS INDEX (written with and without USAGE IS) in place of
      *> PICTURE: compile and run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59245.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A PIC 9 VALUE 7.
       77  I USAGE IS INDEX.
       77  J INDEX.
       77  B PIC X(3) VALUE "ABC".
       01  A-E PIC X.
       PROCEDURE DIVISION.
       P0.
           SET J TO I.
           MOVE A TO A-E
           DISPLAY A-E B.
           EXIT PROGRAM.
       END PROGRAM PB59245.
      *>--- test
      *> id: pb5924-l77-subdivided-85
      *> rules: [1985-SR-VI.5.2.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.5.2.2 (cite.py: OK): "must be grouped
      *> into records according to the rules for formation of record
      *> descriptions"
      *> Items in a hierarchy are described only as a record: a level-05
      *> entry written under a level-77 item forms no record and is
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59246.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A PIC X.
           05  B PIC X.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: pb5924-ws-record-85
      *> rules: [1985-SR-VI.5.2.2-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.5.2.2 (cite.py: OK): "must be grouped
      *> into records according to the rules for formation of record
      *> descriptions"
      *> The same hierarchy grouped into a working-storage record:
      *> compiles, and each group reads its subordinates' content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59247.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X VALUE "P".
           05  G.
               10  B PIC X VALUE "Q".
               10  C PIC 99 VALUE 42.
       PROCEDURE DIVISION.
       P0.
           DISPLAY R.
           DISPLAY G.
           EXIT PROGRAM.
       END PROGRAM PB59247.
