      *>--- conformance-case
      *> id: pb7945_method_paragraph_name_hides_object_data_item
      *> rules: [GR-8.4.6.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "which
      *>     declaration a name refers to is read in the text"}
      *> control: pb7945_method_procedure_name_beside_object_data_item
      *> source-format: fixed
      *>---
      *> kb/Work PB7945 - 8.4.6.1: "When identically named items exist,
      *> a source element's reference to such a name, even when it is a
      *> different type of user-defined word, is to the item which that
      *> source element describes rather than to the item, possessing
      *> the same name, described in another source element". COBOL-85:
      *> X.1.3.8; COBOL-2002 and 2014: 8.4.5, the same words.
      *> The method HI describes NM as a paragraph, so the NM of its
      *> DISPLAY statement (its sequence number area reads <<) is that
      *> paragraph, which is no identifier; the object's data item is
      *> described in another source element.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7945QC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM PIC X(3) VALUE "obj".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
       M.
<<         DISPLAY NM.
           GOBACK.
       NM.
           CONTINUE.
       END METHOD HI.
       IDENTIFICATION DIVISION.
       METHOD-ID. NM.
       PROCEDURE DIVISION.
       M.
           CONTINUE.
       END METHOD NM.
       END OBJECT.
       END CLASS PB7945QC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945Q.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7945QC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB7945QC.
       PROCEDURE DIVISION.
           INVOKE PB7945QC "NEW" RETURNING O.
           INVOKE O "HI".
           INVOKE O "NM".
           STOP RUN.
       END PROGRAM PB7945Q.
