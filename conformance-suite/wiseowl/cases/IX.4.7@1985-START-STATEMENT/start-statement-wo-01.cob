      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6712-start-not-equal
      *> rules: [1985-FMT-IX.4.7.2]
      *> portable: unverified
      *>---
      *> kb/Work PB6712. The KEY phrase of the indexed START statement lists
      *> EQUAL, GREATER, NOT LESS and GREATER OR EQUAL and no NOT EQUAL
      *> (§1985:IX.4.7.2), so at --std 85 KEY IS NOT EQUAL TO is refused
      *> (COBOL0862), and the refusal cites that general format and no §2023
      *> clause, which EditionCitationNetDriftTests asks of this id. Every
      *> later edition refuses it by its own START syntax rule 3.
      *>   cite.py --check §1985:IX.4.7.2 "IS NOT LESS THAN"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6712ST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB6712ST.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT IXF.
           START IXF KEY IS NOT EQUAL TO IX-KEY
               INVALID KEY DISPLAY "INVALID".
           CLOSE IXF.
           STOP RUN.
