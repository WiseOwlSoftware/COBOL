      *>--- conformance-case
      *> id: pb7945_section_name_hides_container_global_condition_name
      *> rules: [GR-8.4.6.1-p1, 2014-GR-8.4.5-p1]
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
      *> PB7945SIN describes NM as a section, so the NM of its IF
      *> statement (its sequence number area reads <<) is that section,
      *> which is no condition: the global condition-name of PB7945S is
      *> not referenced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G IS GLOBAL PIC X VALUE "y".
          88 NM VALUE "y".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB7945SIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945SIN.
       PROCEDURE DIVISION.
       S1 SECTION.
       M.
<<         IF NM DISPLAY "condition" END-IF.
           PERFORM NM.
       X1.
           EXIT PROGRAM.
       NM SECTION.
       P1.
           CONTINUE.
       END PROGRAM PB7945SIN.
       END PROGRAM PB7945S.
