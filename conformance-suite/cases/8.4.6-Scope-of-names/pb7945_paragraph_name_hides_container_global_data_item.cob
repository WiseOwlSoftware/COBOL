      *>--- conformance-case
      *> id: pb7945_paragraph_name_hides_container_global_data_item
      *> rules: [GR-8.4.6.1-p1, 2014-GR-8.4.5-p1, 2002-GR-8.4.5-p1]
      *> flag: {kind: syntax, at: {from: 85}, why: "which declaration
      *>     a name refers to is read in the text"}
      *> control: pb7945_paragraph_name_beside_container_global_data_item
      *> source-format: fixed
      *>---
      *> kb/Work PB7945 - 8.4.6.1: "When identically named items exist,
      *> a source element's reference to such a name, even when it is a
      *> different type of user-defined word, is to the item which that
      *> source element describes rather than to the item, possessing
      *> the same name, described in another source element". COBOL-85:
      *> X.1.3.8; COBOL-2002 and 2014: 8.4.5, the same words.
      *> PB7945PIN describes NM as a paragraph, so the NM of its MOVE
      *> statement (its sequence number area reads <<) is that
      *> paragraph, which is no identifier: the statement is refused,
      *> and never stores in the item of PB7945P. The control performs
      *> the paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM IS GLOBAL PIC X(3) VALUE "out".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB7945PIN".
           DISPLAY NM.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945PIN.
       PROCEDURE DIVISION.
       M.
<<         MOVE "bad" TO NM.
           PERFORM NM.
           EXIT PROGRAM.
       NM.
           CONTINUE.
       END PROGRAM PB7945PIN.
       END PROGRAM PB7945P.
