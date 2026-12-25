      *>--- conformance-case
      *> id: pb7031_fd_optional_words_omitted_85
      *> rules: [1985-FMT-VII.3.2.2, 1985-FMT-VII.3.3.2,
      *>     1985-FMT-VII.3.4.2, 1985-FMT-VII.3.5.2,
      *>     1985-FMT-VII.3.6.2, 1985-FMT-VII.3.8.2]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.2.2 and the clause formats it holds (BLOCK
      *> CONTAINS, RECORD, LABEL RECORDS, VALUE OF, DATA RECORDS,
      *> LINAGE, CODE-SET): the optional words are not underlined in the
      *> general format, so each may be left out. Every FD below leaves
      *> out the words the format brackets: CONTAINS, CHARACTERS, IS,
      *> ARE, IN, SIZE, ON, FROM, TO, LINES, WITH, AT, and the clauses'
      *> optional phrases (RECORD VARYING with no FROM, no TO or no
      *> DEPENDING phrase). The meaning is that of the full forms:
      *>   FA  BLOCK 24, RECORD 6: physical records of 24 characters, the
      *>       unit being CHARACTERS when no unit is written
      *>       (§1985:VII.3.3.2), holding a 6-position logical record
      *>       (§1985:VII.3.8.4 GR3, format 1); CODE-SET ALPHA-STD
      *>       (STANDARD-1); VALUE OF SUITE-LABEL-ITEM names an implementor-name
      *>       and WiseOwl provides it.
      *>   FB  RECORD VARYING 3 TO 8 DEPENDING REC-LEN: variable length
      *>       records of 3 to 8 positions (GR4); REC-LEN is 3 for BBB.
      *>   FC  RECORD VARYING FROM 3 DEPENDING REC-LEN: minimum 3, the
      *>       maximum is the largest record described (GR7): 8.
      *>   FE  RECORD VARYING TO 6: the maximum is 6, the minimum the
      *>       smallest record described (GR6): 6.
      *>   FK  RECORD 5 TO 9: format 3, records of 5 to 9 positions
      *>       whose size the record description gives (GR14): 7.
      *>   FF  LINAGE 5 FOOTING 4 TOP 1 BOTTOM 1: a page body of 5
      *>       lines, footing at 4, top and bottom margin of 1. After
      *>       OPEN OUTPUT LINAGE-COUNTER is 1 (§1985:VII.3.7.4 GR9d) and
      *>       the write AFTER ADVANCING 1 LINE that is the default adds
      *>       1 (GR9c.3): 2.
      *> Each record file is written then read back; the records are
      *> shown with the length each READ sets in REC-LEN
      *> (§1985:VII.3.8.4 GR11).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031Q.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA-STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN "pb7031qa.dat" ORGANIZATION SEQUENTIAL.
           SELECT FB ASSIGN "pb7031qb.dat" ORGANIZATION SEQUENTIAL.
           SELECT FC ASSIGN "pb7031qc.dat" ORGANIZATION SEQUENTIAL.
           SELECT FE ASSIGN "pb7031qe.dat" ORGANIZATION SEQUENTIAL.
           SELECT FF ASSIGN "pb7031qf.dat" ORGANIZATION SEQUENTIAL.
           SELECT FK ASSIGN "pb7031qk.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FA
           BLOCK 24
           RECORD 6
           LABEL RECORD STANDARD
           VALUE OF SUITE-LABEL-ITEM "pb7031qa.dat"
           DATA RECORD FA-REC
           CODE-SET ALPHA-STD.
       01  FA-REC PIC X(6).
       FD  FB
           BLOCK 2 TO 4 RECORDS
           RECORD VARYING 3 TO 8 DEPENDING REC-LEN
           LABEL RECORDS STANDARD
           DATA RECORDS FB-REC.
       01  FB-REC PIC X(8).
       FD  FC
           RECORD VARYING FROM 3 DEPENDING REC-LEN.
       01  FC-REC PIC X(8).
       FD  FE
           RECORD VARYING TO 6.
       01  FE-REC PIC X(6).
       FD  FF
           LINAGE 5 FOOTING 4 TOP 1 BOTTOM 1.
       01  FF-REC PIC X(4).
       FD  FK
           RECORD 5 TO 9.
       01  FK-REC PIC X(7).
       WORKING-STORAGE SECTION.
       01  REC-LEN PIC 9.
       01  LEN-E PIC Z9.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA FB FC FE FF FK.
           MOVE "AAAAAA" TO FA-REC.
           WRITE FA-REC.
           MOVE 3 TO REC-LEN.
           MOVE "BBB" TO FB-REC.
           WRITE FB-REC.
           MOVE 4 TO REC-LEN.
           MOVE "CCCC" TO FC-REC.
           WRITE FC-REC.
           MOVE "EEEEEE" TO FE-REC.
           WRITE FE-REC.
           MOVE "KKKKKKK" TO FK-REC.
           WRITE FK-REC.
           MOVE "FFFF" TO FF-REC.
           WRITE FF-REC.
           MOVE LINAGE-COUNTER OF FF TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "FF LC " WS-LC-E.
           CLOSE FA FB FC FE FF FK.
           OPEN INPUT FA FB FC FE FK.
           READ FA AT END DISPLAY "FA EMPTY".
           DISPLAY "FA " FA-REC.
           READ FB AT END DISPLAY "FB EMPTY".
           MOVE REC-LEN TO LEN-E.
           DISPLAY "FB " LEN-E " " FB-REC (1:REC-LEN).
           READ FC AT END DISPLAY "FC EMPTY".
           MOVE REC-LEN TO LEN-E.
           DISPLAY "FC " LEN-E " " FC-REC (1:REC-LEN).
           READ FE AT END DISPLAY "FE EMPTY".
           DISPLAY "FE " FE-REC.
           READ FK AT END DISPLAY "FK EMPTY".
           DISPLAY "FK " FK-REC.
           CLOSE FA FB FC FE FK.
           STOP RUN.
