      *>--- conformance-case
      *> id: 1985-GR-VII_4_3_4-12
      *> rules: [1985-GR-VII.4.3.4-12]
      *> accept: [85]
      *> requires: [open-reversed-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6897: NOT PORTABLE. "The NO REWIND and REVERSED phrases will be ignored if they do not apply to
      *> the storage medium on which the file resides" (§1985:VII.4.3.4 GR10), and which storage medium the ASSIGN
      *> literal names is the implementor's (§1985:VII.2.3.4 GR3). The READ order REC03 REC02 REC01 below holds only
      *> where REVERSED applies, so a conforming implementation that ignores it reads REC01 REC02 REC03 and no portable
      *> program observes GR12. Withdrawn from the portable suite; row GR12 has no portable witness.
      *> §1985:VII.4.3.4 GR12 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REVTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "REVFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "REC01" TO SEQ-REC.
           WRITE SEQ-REC.
           MOVE "REC02" TO SEQ-REC.
           WRITE SEQ-REC.
           MOVE "REC03" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE REVERSED.
           PERFORM READ-PARA UNTIL EOF-FLAG = "Y".
           CLOSE SEQ-FILE.
           STOP RUN.
       READ-PARA.
           READ SEQ-FILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N" DISPLAY SEQ-REC.
