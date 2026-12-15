      *>--- conformance-case
      *> id: pb7028_system_names_85
      *> rules: [1985-SR-IV.4.2.2.1.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7151: NOT PORTABLE. Its subject is the spelling of a
      *>   computer-name, whose formation is the implementor's
      *>   (§1985:C.2 item 8; §1985:IV.4.2.2.1.2 p1): a conforming
      *>   implementation may refuse HOST-1. Its other system-name, the
      *>   ASSIGN implementor-name SYSFILE, is the implementor's too
      *>   (§1985:C.2 item 49).
      *> kb/Work PB7028: §1985:IV.4.2.2.1.2 (cite.py: OK): "There are
      *> three types of system-names: 1. computer-name 2.
      *> implementor-name 3. language-name" and p3 (cite.py: OK):
      *> "Within a given implementation these three types of
      *> system-names form disjoint sets; a given system-name may
      *> belong to one and only one of them." Each is a COBOL word
      *> "used to communicate with the operating environment" whose
      *> characters are letters, digits and hyphens.
      *> The program uses a computer-name in the SOURCE-COMPUTER and
      *> OBJECT-COMPUTER paragraphs (HOST-1, where each paragraph's
      *> format asks for a computer-name) and an implementor-name in
      *> the ASSIGN clause (SYSFILE, the name the file-control entry
      *> asks for); the two words are different, as the sets are
      *> disjoint, and each is used in the one place its type belongs.
      *> Derivation: the file SYSFILE receives the record ONE, the
      *> program reads it back into an item and shows SYS ONE.
      *> How it can fail: a compiler that rejects a system-name in
      *> either position or confuses the computer-name with the file's
      *> implementor-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028SYS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. HOST-1.
       OBJECT-COMPUTER. HOST-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO SYSFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SF-R PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-IN PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "ONE" TO SF-R.
           WRITE SF-R.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF INTO WS-IN AT END DISPLAY "SYS NONE".
           CLOSE SF.
           DISPLAY "SYS " WS-IN.
           STOP RUN.
