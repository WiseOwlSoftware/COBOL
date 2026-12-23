      *>--- conformance-case
      *> id: pb7945_type_name_hides_container_global_data_item
      *> rules: [GR-8.4.6.1-p1, 2014-GR-8.4.5-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "which
      *>     declaration a name refers to is read in the text"}
      *> control: pb7945_type_name_beside_container_global_data_item
      *> source-format: fixed
      *>---
      *> kb/Work PB7945 - 8.4.6.1: "When identically named items exist,
      *> a source element's reference to such a name, even when it is a
      *> different type of user-defined word, is to the item which that
      *> source element describes rather than to the item, possessing
      *> the same name, described in another source element". COBOL-85:
      *> X.1.3.8; COBOL-2002 and 2014: 8.4.5, the same words.
      *> PB7945TIN describes NM as a type, so the NM of its MOVE
      *> statement (its sequence number area reads <<) is that
      *> type-name, which is no identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM IS GLOBAL PIC X(3) VALUE "out".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB7945TIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945TIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM TYPEDEF PIC X(5).
       PROCEDURE DIVISION.
       M.
<<         MOVE "typed" TO NM.
           GOBACK.
       END PROGRAM PB7945TIN.
       END PROGRAM PB7945T.
