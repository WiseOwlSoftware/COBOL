      *>--- conformance-case
      *> id: sequences_of_a_data_name_key_and_an_alternate_key_name
      *> rules: [2002-SR-12.3.4.6.2-2, 2002-SR-12.3.4.6.2-4,
      *>    2002-SR-12.3.4.6.2-5]
      *> accept: [2002]
      *> requires: [A.3-40, A.3-41]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.6.2 SR4: a data-name of the clause is "a name
      *> specified as the data-name in an ALTERNATE RECORD KEY
      *> clause or in a RECORD KEY clause"; SR5 says the same of a
      *> record-key-name. Here the data-name HK is the prime key
      *> and the record-key-name ALTK, made of H1 and H2, the
      *> alternate one; the other half of each rule is in
      *> key_level_and_national_sequences.
      *> Under REV the order is C, B, A. The records are 1: HK A,
      *> ALTK AB; 2: HK B, ALTK BA; 3: HK C, ALTK BB.
      *> By HK: C, B, A, so 3, 2, 1. By ALTK: BB, BA, AB, so 3, 2,
      *> 1 too; the records are written so that a sequence that is
      *> not REV gives 1, 2, 3.
      *> Fails if one of the two names is refused in the clause, or
      *> if its key keeps the native sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYSEQB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "CBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT H ASSIGN TO "KEYSEQB.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS HK
               ALTERNATE RECORD KEY IS ALTK SOURCE IS H1 H2
               COLLATING SEQUENCE OF HK IS REV
               COLLATING SEQUENCE OF ALTK IS REV
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  H.
       01  HR.
           05  HK PIC X.
           05  H1 PIC X.
           05  HT PIC X.
           05  H2 PIC X.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT H
           MOVE "A" TO HK MOVE "A" TO H1 MOVE "B" TO H2
           MOVE "1" TO HT WRITE HR
           DISPLAY "WRITE " FS
           MOVE "B" TO HK MOVE "B" TO H1 MOVE "A" TO H2
           MOVE "2" TO HT WRITE HR
           DISPLAY "WRITE " FS
           MOVE "C" TO HK MOVE "B" TO H1 MOVE "B" TO H2
           MOVE "3" TO HT WRITE HR
           DISPLAY "WRITE " FS
           CLOSE H
           OPEN INPUT H
           READ H NEXT RECORD
           DISPLAY "HK " HT " " FS
           PERFORM TWO-MORE
           MOVE "B" TO H1 H2
           READ H KEY IS ALTK
           DISPLAY "ALTK " HT " " FS
           PERFORM TWO-MORE
           CLOSE H
           STOP RUN.
       TWO-MORE.
           PERFORM 2 TIMES
               READ H NEXT RECORD
               DISPLAY "NEXT " HT " " FS
           END-PERFORM.
