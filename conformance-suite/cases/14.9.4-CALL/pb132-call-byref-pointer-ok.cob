      *>--- conformance-case
      *> id: pb132-call-byref-pointer-ok
      *> rules: [2002-SR-14.8.4.2-11, 2014-SR-14.9.4.2-10,
      *>    SR-14.9.4.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb132-call-byref-pointer: the pointer is passed
      *> BY CONTENT, which the rule does not name, and the called
      *> program receives its value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N3C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PT TO NULL
           CALL "PB132N3CS" USING BY CONTENT PT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N3CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE POINTER.
       PROCEDURE DIVISION USING L.
       P1.
           IF L = NULL DISPLAY "NULL" ELSE DISPLAY "NOT NULL" END-IF
           GOBACK.
       END PROGRAM PB132N3CS.
       END PROGRAM PB132N3C.
