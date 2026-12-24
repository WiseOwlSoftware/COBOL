      *>--- conformance-case
      *> id: pb5070_padding_one_character
      *> rules: []
      *> accept: [85, 2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB5070 - 1985:VII.2.7.3 SR1 "Literal-1 must be a one-character nonnumeric literal." and SR3 "Data-name-1
      *> must be defined in the Data Division as a one-character data item of the category alphanumeric" (2002:12.3.4.10.2
      *> SR1, SR3). "*" and WS-PAD (PIC X, working-storage) meet both. The clause is deleted from 2014; WiseOwl COBOL has
      *> no blocking, so the padding character changes no I-O (1985:VII.2.7.4 GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5070PO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAD-FILE ASSIGN TO "PB5070P1.DAT"
               PADDING CHARACTER IS "*".
           SELECT PAD-FILE2 ASSIGN TO "PB5070P2.DAT"
               PADDING CHARACTER IS WS-PAD.
       DATA DIVISION.
       FILE SECTION.
       FD  PAD-FILE.
       01  PAD-REC PIC X(10).
       FD  PAD-FILE2.
       01  PAD-REC2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-PAD PIC X VALUE "#".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
