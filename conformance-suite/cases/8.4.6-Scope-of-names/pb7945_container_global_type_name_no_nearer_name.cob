      *>--- conformance-case
      *> id: pb7945_container_global_type_name_no_nearer_name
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
      *> PB7945GIN describes no NM, so its TYPE clause names the global
      *> type of PB7945G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM IS TYPEDEF GLOBAL.
          02 A PIC X(3) VALUE "typ".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB7945GIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945GIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V TYPE NM.
       PROCEDURE DIVISION.
       M.
           MOVE "set" TO A OF V.
           DISPLAY A OF V.
           GOBACK.
       END PROGRAM PB7945GIN.
       END PROGRAM PB7945G.
