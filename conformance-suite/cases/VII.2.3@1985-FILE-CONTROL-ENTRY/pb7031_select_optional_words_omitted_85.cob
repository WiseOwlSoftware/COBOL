      *>--- conformance-case
      *> id: pb7031_select_optional_words_omitted_85
      *> rules: [1985-FMT-VII.2.3.2, 1985-FMT-VII.2.7.2,
      *>     1985-FMT-VII.2.9.2, 1985-FMT-VII.2.10.2,
      *>     1985-FMT-VII.2.12.2]
      *> accept: [85]
      *> requires: [A.3-28, multiple-file-tape-removed-2002, padding-character-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the implementor chooses which forms of the
      *> RERUN clause exist (§1985:VII.2.12.4 GR2: "The implementor
      *> must provide at least one of the specified forms").
      *> §1985:VII.2.3.2, VII.2.7.2, VII.2.9.2, VII.2.10.2 and
      *> VII.2.12.2 (THE FILE CONTROL ENTRY AND THE I-O-CONTROL
      *> PARAGRAPH), optional words left out as the formats allow:
      *> TO after ASSIGN, AREA and AREAS after RESERVE, IS after
      *> ORGANIZATION and after PADDING CHARACTER, CHARACTER after
      *> PADDING, MODE after ACCESS, END OF in the RERUN clause. The
      *> meaning is that of the full forms: FG reserves 2 areas, is
      *> sequential in organization and access, pads with the item
      *> PAD-CH; FH reserves 1 area and pads with "*"; FJ reserves 3
      *> areas. The I-O-CONTROL paragraph repeats the MULTIPLE FILE TAPE
      *> clause (§1985:VII.2.11.2), one reel holding FG and FH and
      *> another FJ, and gives RERUN EVERY REEL OF FG and RERUN ON FH
      *> EVERY UNIT OF FJ, with no END OF (the two phrases name
      *> different file-name-2, §1985:VII.2.12.3 SR4b). Each file is
      *> written and read back: its record is what was written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FG ASSIGN "pb7031rg.dat"
               RESERVE 2 AREAS
               ORGANIZATION SEQUENTIAL
               PADDING PAD-CH
               ACCESS SEQUENTIAL.
           SELECT FH ASSIGN "pb7031rh.dat"
               RESERVE 1 AREA
               PADDING CHARACTER "*".
           SELECT FJ ASSIGN "pb7031rj.dat" RESERVE 3.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS FG POSITION 1 FH POSITION 2
           MULTIPLE FILE TAPE CONTAINS FJ POSITION 1
           RERUN ON SYSCKPT EVERY REEL OF FG
           RERUN ON FH EVERY UNIT OF FJ.
       DATA DIVISION.
       FILE SECTION.
       FD  FG.
       01  FG-REC PIC X(4).
       FD  FH.
       01  FH-REC PIC X(4).
       FD  FJ.
       01  FJ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  PAD-CH PIC X VALUE "*".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FG.
           MOVE "GGGG" TO FG-REC.
           WRITE FG-REC.
           CLOSE FG.
           OPEN OUTPUT FH.
           MOVE "HHHH" TO FH-REC.
           WRITE FH-REC.
           CLOSE FH.
           OPEN OUTPUT FJ.
           MOVE "JJJJ" TO FJ-REC.
           WRITE FJ-REC.
           CLOSE FJ.
           OPEN INPUT FG.
           READ FG AT END DISPLAY "FG EMPTY".
           DISPLAY "FG " FG-REC.
           CLOSE FG.
           OPEN INPUT FH.
           READ FH AT END DISPLAY "FH EMPTY".
           DISPLAY "FH " FH-REC.
           CLOSE FH.
           OPEN INPUT FJ.
           READ FJ AT END DISPLAY "FJ EMPTY".
           DISPLAY "FJ " FJ-REC.
           CLOSE FJ.
           STOP RUN.
