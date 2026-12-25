      *>--- conformance-case
      *> id: pb7945_paragraph_name_beside_container_global_data_item
      *> rules: [GR-8.4.6.1-p1, 2014-GR-8.4.5-p1, 2002-SR-8.3.1.1.1-p3,
      *>    2014-SR-8.3.1.1.1-p3, 2002-GR-8.4.5-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB7945 - 8.4.6.1: "When identically named items exist,
      *> a source element's reference to such a name, even when it is a
      *> different type of user-defined word, is to the item which that
      *> source element describes rather than to the item, possessing
      *> the same name, described in another source element". COBOL-85:
      *> X.1.3.8; COBOL-2002 and 2014: 8.4.5, the same words.
      *> PB7945CIN describes NM as a paragraph, so its PERFORM names
      *> that paragraph. A paragraph-name is local to its program ("may
      *> be referenced only by statements in the source element in
      *> which the user-defined word is declared"), so it hides nothing
      *> from PB7945CDEEP, whose NM is the item of PB7945C, the nearest
      *> global name of the spelling (8.4.6.2.1 GR3 b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM IS GLOBAL PIC X(3) VALUE "out".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB7945CIN".
           DISPLAY NM.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945CIN.
       PROCEDURE DIVISION.
       M.
           PERFORM NM.
           CALL "PB7945CDEEP".
           GO TO X.
       NM.
           DISPLAY "paragraph".
       X.
           EXIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945CDEEP.
       PROCEDURE DIVISION.
       M.
           DISPLAY NM.
           MOVE "new" TO NM.
       END PROGRAM PB7945CDEEP.
       END PROGRAM PB7945CIN.
       END PROGRAM PB7945C.
