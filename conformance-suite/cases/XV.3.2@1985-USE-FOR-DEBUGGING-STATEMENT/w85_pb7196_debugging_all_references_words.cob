      *>--- conformance-case
      *> id: w85_pb7196_debugging_all_references_words
      *> rules: [1985-FMT-XV.3.2.2, 1985-GR-XV.3.2.4-5,
      *>    1985-GR-XV.3.2.4-6]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014, use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE. Every expected line past the main path is
      *> printed by a debugging section, and the debugging sections
      *> run only where the object time switch is on, which "cannot
      *> be addressed in the program; it is controlled outside the
      *> COBOL environment" (§1985:XV.1.3.4): with the switch off a
      *> conforming implementation shows none of them.
      *>
      *> 85-only witness (kb/Work PB7196): the optional words of the
      *> phrase [ALL REFERENCES OF] identifier-1 of the USE FOR
      *> DEBUGGING general format (§1985:XV.3.2.2) written in each of
      *> their combinations, REFERENCES and OF both, REFERENCES
      *> alone, OF alone, neither, and the identifier without the
      *> phrase.
      *>   DBG1 names CD1, ALL REFERENCES T1 and F1: the phrase
      *>     without OF, between the cd-name-1 and file-name-1
      *>     operands of the format.
      *>   DBG2 names CD2, ALL OF T2 and F2: the phrase without
      *>     REFERENCES.
      *>   DBG3 names ALL REFERENCES OF T3, DBG4 ALL T4, DBG5 T5.
      *> Each name is in one statement, once ("Any given identifier,
      *> cd-name, file-name, or procedure-name may appear in only
      *> one USE FOR DEBUGGING statement and may appear only once in
      *> that statement.", syntax rule 6). Expected, from
      *> §1985:XV.3.2.4: with the ALL REFERENCES OF phrase, general
      *> rule 5d runs the section "for every statement that
      *> explicitly references identifier-1", for any other COBOL
      *> statement immediately after its execution: DISPLAY T1 shows
      *> its text, then DBG1 shows its name T1, and likewise T2 and
      *> DBG2, T3 and DBG3 and T4 and DBG4. The words REFERENCES and
      *> OF are the optional words of the phrase, so all four
      *> spellings mean the same. Without the phrase, general rule
      *> 6c runs the section only after a statement that "explicitly
      *> references and causes the content of the data item
      *> referenced by identifier-1 to be changed": DISPLAY T5 runs
      *> no section, and MOVE "Z" TO T5 runs DBG5, with the name T5.
      *> The sections' own statements run no section (general rule
      *> 1), and the CDs and files are named only, referenced by no
      *> statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7196D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P7196F1".
           SELECT F2 ASSIGN TO "P7196F2".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X.
       FD  F2.
       01  F2-REC PIC X.
       WORKING-STORAGE SECTION.
       01  T1 PIC X VALUE "1".
       01  T2 PIC X VALUE "2".
       01  T3 PIC X VALUE "3".
       01  T4 PIC X VALUE "4".
       01  T5 PIC X VALUE "5".
       COMMUNICATION SECTION.
       CD  CD1 FOR I-O
           STATUS KEY IS C1-STAT.
       CD  CD2 FOR I-O
           STATUS KEY IS C2-STAT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG1 SECTION.
           USE FOR DEBUGGING ON CD1 ALL REFERENCES T1 F1.
       D1-BODY.
           DISPLAY "DBG1 " DEBUG-NAME (1:2).
       DBG2 SECTION.
           USE FOR DEBUGGING ON CD2 ALL OF T2 F2.
       D2-BODY.
           DISPLAY "DBG2 " DEBUG-NAME (1:2).
       DBG3 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF T3.
       D3-BODY.
           DISPLAY "DBG3 " DEBUG-NAME (1:2).
       DBG4 SECTION.
           USE FOR DEBUGGING ON ALL T4.
       D4-BODY.
           DISPLAY "DBG4 " DEBUG-NAME (1:2).
       DBG5 SECTION.
           USE FOR DEBUGGING ON T5.
       D5-BODY.
           DISPLAY "DBG5 " DEBUG-NAME (1:2).
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           DISPLAY "T1 " T1.
           DISPLAY "T2 " T2.
           DISPLAY "T3 " T3.
           DISPLAY "T4 " T4.
           DISPLAY "T5 " T5.
           MOVE "Z" TO T5.
           DISPLAY "END".
           STOP RUN.
