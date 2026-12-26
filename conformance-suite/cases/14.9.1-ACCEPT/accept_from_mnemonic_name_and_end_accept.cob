      *>--- conformance-case
      *> id: accept_from_mnemonic_name_and_end_accept
      *> rules: [FMT-14.9.1.2, 2014-FMT-14.9.1.1, 2002-FMT-14.8.1.1]
      *> accept: {from: 2002}
      *> stdin: accept_from_mnemonic_name_and_end_accept.in
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.2 format 1 (§2014:14.9.1.1, §2002:14.8.1.1):
      *> ACCEPT identifier-1 [ FROM mnemonic-name-1 ] [ END-ACCEPT ].
      *> Both optional parts are written in one statement. The first
      *> ACCEPT takes the line HELLO from the standard input and the
      *> second one, ended by END-ACCEPT inside an IF statement, the
      *> line WORLD.
      *> Fails if END-ACCEPT is taken after identifier-1 only: the
      *> statement is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCMNEND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-ACCEPT-DEVICE IS DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(5) VALUE "NONE".
       01  Y PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT X FROM DEV END-ACCEPT
           IF X = "HELLO"
               ACCEPT Y FROM DEV END-ACCEPT
           END-IF
           DISPLAY X
           DISPLAY Y
           STOP RUN.
