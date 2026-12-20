      *>--- conformance-case
      *> id: w85_pb7035_send_formats_both_output_cd_kinds
      *> rules: [1985-FMT-XIV.3.6.2, 1985-SR-XIV.3.6.3-1,
      *>    1985-SR-XIV.3.6.3-4]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The program writes the MCS
      *> definitions in WiseOwl's own format (the file mcs.json), and
      *> the queues and terminals its CDs name "must have been
      *> previously defined to the message control system (MCS)"
      *> (§1985:XIV.2.2.4 GR4) by means the standard leaves to the
      *> implementor: no other implementation reads that file.
      *>
      *> 85-only witness (kb/Work PB7035): each alternative of the
      *> SEND general format (§1985:XIV.3.6.2) once, on the CDs its
      *> syntax rules allow. §1985:XIV.3.6.3 "Cd-name-1 must
      *> reference an output CD or input-output CD.": the output CD
      *> COUT takes every form below, the input-output CD CIO a
      *> format 1 SEND and a format 2 one. The forms, in order: format
      *> 1 (FROM only); format 2 with the FROM phrase and each
      *> indicator ESI, EMI, EGI and identifier-2; BEFORE and AFTER
      *> ADVANCING with integer-1 and identifier-3, with LINE and
      *> LINES, with PAGE and with the mnemonic-name defined in
      *> SPECIAL-NAMES ("the name is identified with a particular
      *> feature specified by the implementor. The mnemonic-name is
      *> defined in the SPECIAL-NAMES paragraph in the Environment
      *> Division."); REPLACING LINE; and a SEND without the FROM
      *> phrase. The destination D1 of the MCS definitions the
      *> program writes first (the file mcs.json of this
      *> implementation's message control system) feeds the queue
      *> Q1, and each SEND releases its portion to it, so each
      *> statement completes with the status key 00, "No error detected.
      *> Action completed." (§1985:XIV.2.2.5, Table 1; §1985:XIV.3.6.4
      *> GR4 sets the status key).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-PAGE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       WORKING-STORAGE SECTION.
       01  T-A PIC X(5) VALUE "AAAAA".
       01  IND PIC 9 VALUE 0.
       01  N-LINES PIC 9 VALUE 2.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS OUT-CNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 3 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       CD  CIO FOR I-O
           MESSAGE DATE IS IO-DATE
           MESSAGE TIME IS IO-TIME
           SYMBOLIC TERMINAL IS IO-TERM
           TEXT LENGTH IS IO-LEN
           END KEY IS IO-END
           STATUS KEY IS IO-STAT.
       PROCEDURE DIVISION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """terminals"":[{""name"":""TM""}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """destinations"":[{""name"":""D1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """deliverTo"":""Q1""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           MOVE 1 TO OUT-CNT.
           MOVE "D1" TO OUT-DEST (1).
           MOVE 5 TO OUT-LEN.
           SEND COUT FROM T-A.
           DISPLAY "FORMAT 1        " OUT-STAT.
           SEND COUT FROM T-A WITH ESI.
           DISPLAY "ESI             " OUT-STAT.
           SEND COUT FROM T-A WITH EMI.
           DISPLAY "EMI             " OUT-STAT.
           SEND COUT FROM T-A WITH EGI.
           DISPLAY "EGI             " OUT-STAT.
           MOVE 0 TO IND.
           SEND COUT FROM T-A WITH IND.
           DISPLAY "IDENTIFIER-2    " OUT-STAT.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING 1 LINE.
           DISPLAY "AFTER 1 LINE    " OUT-STAT.
           SEND COUT FROM T-A WITH EMI BEFORE ADVANCING 2 LINES.
           DISPLAY "BEFORE 2 LINES  " OUT-STAT.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING N-LINES LINES.
           DISPLAY "AFTER IDENT     " OUT-STAT.
           SEND COUT FROM T-A WITH EMI BEFORE ADVANCING N-LINES LINE.
           DISPLAY "BEFORE IDENT    " OUT-STAT.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING PAGE.
           DISPLAY "AFTER PAGE      " OUT-STAT.
           SEND COUT FROM T-A WITH EMI BEFORE ADVANCING PAGE.
           DISPLAY "BEFORE PAGE     " OUT-STAT.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING TOP-PAGE.
           DISPLAY "AFTER MNEMONIC  " OUT-STAT.
           SEND COUT FROM T-A WITH EMI BEFORE ADVANCING TOP-PAGE.
           DISPLAY "BEFORE MNEMONIC " OUT-STAT.
           SEND COUT FROM T-A WITH EMI AFTER ADVANCING 2 LINES
               REPLACING LINE.
           DISPLAY "REPLACING LINE  " OUT-STAT.
           SEND COUT WITH EMI.
           DISPLAY "NO FROM         " OUT-STAT.
           MOVE "TM" TO IO-TERM.
           MOVE 5 TO IO-LEN.
           SEND CIO FROM T-A.
           DISPLAY "I-O FORMAT 1    " IO-STAT.
           SEND CIO FROM T-A WITH EMI AFTER ADVANCING 1 LINE.
           DISPLAY "I-O FORMAT 2    " IO-STAT.
           STOP RUN.
