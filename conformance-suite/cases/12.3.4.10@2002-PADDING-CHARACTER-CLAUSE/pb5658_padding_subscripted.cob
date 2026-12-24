      *>--- conformance-case
      *> id: pb5658_padding_subscripted
      *> rules: [2002-SR-12.3.4.10.2-2, 2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - at COBOL-2002 the PADDING CHARACTER clause's
      *> data-name-1 takes a subscript: its rule says only "Data-name-1
      *> may be qualified."
      *>   cite.py: OK  §2002:12.3.4.10.2 SR2
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed".
      *>   cite.py: OK  §2002:5.1.3
      *> A table element reference shall be subscripted, and each
      *> subscript is an integer literal (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT).
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> "If the PADDING CHARACTER clause is not applicable to the
      *> device type to which the file is assigned, the creation or
      *> recognition of padding characters shall not occur."
      *>   cite.py: OK  §2002:12.3.4.10.3 GR2
      *> WiseOwl COBOL's sequential files are not blocked, so the clause
      *> changes no input-output (docs/FILES_DESIGN.md); the test proves
      *> the subscripted operand is translated and the file still writes
      *> and reads. Fails if the subscript is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "P5658P1.DAT"
               ORGANIZATION SEQUENTIAL
               PADDING CHARACTER IS PC (2).
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 PCT.
          05 PC PIC X OCCURS 2.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
           MOVE "A" TO PC (1) MOVE "B" TO PC (2)
           OPEN OUTPUT SQ
           WRITE SQ-REC FROM "X1"
           CLOSE SQ
           OPEN INPUT SQ
           PERFORM UNTIL EOF-SW = "Y"
             READ SQ AT END MOVE "Y" TO EOF-SW
               NOT AT END DISPLAY "[" SQ-REC "]"
             END-READ
           END-PERFORM
           CLOSE SQ
           STOP RUN.
