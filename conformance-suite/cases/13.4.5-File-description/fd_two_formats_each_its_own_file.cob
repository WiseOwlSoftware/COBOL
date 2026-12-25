      *>--- conformance-case
      *> id: fd_two_formats_each_its_own_file
      *> rules: [SR-13.4.5.3-5, SR-13.4.5.3-7, GR-13.4.5.4-1,
      *>    FMT-13.4.5.2, 2002-FMT-13.3.4.1, 2014-FMT-13.4.4.1,
      *>    2002-SR-13.3.4.2-4, 2014-SR-13.4.4.2-4, 2002-SR-13.3.4.2-6,
      *>    2014-SR-13.4.4.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR5: format 1 is the entry of a sequential
      *> file, with the LINAGE clause and without it. SR7: format 2 is
      *> the entry of a relative file or an indexed file.
      *> The BLOCK clause of format 2 is written with integer-1 TO and
      *> CHARACTERS (RL) and without them and CONTAINS (IX).
      *> GR1: "A file description entry associates file-name-1 with a
      *> file connector." The four files are open together and each
      *> gets another record, so each READ gives the record that was
      *> written through the same file-name.
      *> The LINAGE-COUNTER of the file with the LINAGE clause is 1
      *> after OPEN OUTPUT and 3 after an advance of 2 lines
      *> (§2023:13.18.34.4 GR7).
      *> Fails if a clause of a format is refused for its file, or if
      *> two file-names share a connector: a READ then gives the
      *> record of another file, or none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDTWOF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "FDTWOF1.DAT".
           SELECT LG ASSIGN TO "FDTWOF2.DAT".
           SELECT RL ASSIGN TO "FDTWOF3.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT IX ASSIGN TO "FDTWOF4.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ IS GLOBAL
           BLOCK CONTAINS 2 RECORDS
           RECORD CONTAINS 6 CHARACTERS.
       01  SQ-REC PIC X(6).
       FD  LG IS GLOBAL
           RECORD CONTAINS 6 CHARACTERS
           LINAGE IS 20 LINES.
       01  LG-REC PIC X(6).
       FD  RL IS GLOBAL
           BLOCK CONTAINS 6 TO 60 CHARACTERS
           RECORD CONTAINS 6 CHARACTERS.
       01  RL-REC PIC X(6).
       FD  IX IS GLOBAL
           BLOCK 60
           RECORD CONTAINS 6 CHARACTERS.
       01  IX-REC.
           05  IX-KEY PIC X.
           05  IX-TXT PIC X(5).
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SQ LG RL IX.
           MOVE LINAGE-COUNTER TO E.
           DISPLAY "LINAGE-COUNTER " E.
           MOVE "SEQUEN" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "PRINTE" TO LG-REC.
           WRITE LG-REC BEFORE ADVANCING 2 LINES.
           MOVE LINAGE-COUNTER TO E.
           DISPLAY "LINAGE-COUNTER " E.
           MOVE "RELATI" TO RL-REC.
           WRITE RL-REC.
           MOVE "7INDEX" TO IX-REC.
           WRITE IX-REC.
           CLOSE SQ LG RL IX.
           OPEN INPUT SQ RL IX.
           READ IX AT END DISPLAY "NO RECORD" END-READ.
           READ RL AT END DISPLAY "NO RECORD" END-READ.
           READ SQ AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY SQ-REC.
           DISPLAY RL-REC.
           DISPLAY IX-REC.
           CLOSE SQ RL IX.
           STOP RUN.
