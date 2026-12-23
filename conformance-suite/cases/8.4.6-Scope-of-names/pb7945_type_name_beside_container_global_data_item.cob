      *>--- conformance-case
      *> id: pb7945_type_name_beside_container_global_data_item
      *> rules: [GR-8.4.6.1-p1, 2014-GR-8.4.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7945 - 8.4.6.1: "When identically named items exist,
      *> a source element's reference to such a name, even when it is a
      *> different type of user-defined word, is to the item which that
      *> source element describes rather than to the item, possessing
      *> the same name, described in another source element". COBOL-85:
      *> X.1.3.8; COBOL-2002 and 2014: 8.4.5, the same words.
      *> PB7945LIN describes NM as a type, so argument-1 of its LENGTH
      *> function, which may be a type-name (15.50.3 AR1; COBOL-2002
      *> 15.39.2 rule 1, COBOL-2014 15.46.2 rule 1), is that type of 5
      *> character positions, not the 3 of the global item of PB7945L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM IS GLOBAL PIC X(3) VALUE "out".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB7945LIN".
           DISPLAY NM.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945LIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM TYPEDEF PIC X(5).
       PROCEDURE DIVISION.
       M.
           IF FUNCTION LENGTH(NM) = 5 DISPLAY "type"
           ELSE DISPLAY "item" END-IF.
           GOBACK.
       END PROGRAM PB7945LIN.
       END PROGRAM PB7945L.
