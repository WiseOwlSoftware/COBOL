      *>--- conformance-case
      *> id: pb6389-multiple-file-reel-relative-member-85
      *> rules: [1985-GR-VII.4.3.4-20]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR20d (THE OPEN STATEMENT): "Whenever a set
      *> of files resides on a multiple file reel, and one of this set
      *> of files is referenced in an OPEN statement, the following
      *> rules apply: ... d. Each of the files must be a sequential
      *> file." The MULTIPLE FILE TAPE clause below puts the relative
      *> file REL-F on the reel with SEQ-F (§1985:VII.2.11.1), so
      *> the OPEN of SEQ-F breaks rule d. A refusal: WiseOwl refuses it
      *> at 85 with COBOL6816, and its message names the member's
      *> organization, RELATIVE, the fact the programmer needs to fix
      *> the reel (§2023:4.2.2: the indication is of the violation).
      *> It fails when the OPEN is accepted, and when the message
      *> names anything other than RELATIVE as REL-F's organization
      *> (kb/Work PB6389: it printed a delegate's type name).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6389R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-F ASSIGN TO TAPE1
               ORGANIZATION IS SEQUENTIAL.
           SELECT REL-F ASSIGN TO TAPE1
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS SEQ-F POSITION 1
               REL-F POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-F LABEL RECORDS ARE STANDARD.
       01  REC-S PIC X(10).
       FD  REL-F LABEL RECORDS ARE STANDARD.
       01  REC-R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT SEQ-F.
           CLOSE SEQ-F.
           STOP RUN.
